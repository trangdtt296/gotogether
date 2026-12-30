"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { UnsavedChangesGuard } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { FilterGrid, FilterWide, LoadError } from "@/components/data";
import { PageHeader } from "@/components/layout";
import {
  Banner,
  Button,
  ConfirmDialog,
  EmptyState,
  Icon,
  Input,
  Select,
  Skeleton,
  toast,
  DifficultyBadge,
  type Difficulty,
} from "@/components/ui";
import { listEmptyText, listPlaceholder } from "@/components/ui/Dropdown/listText";
import { cityQueryKeys } from "@/features/cities/types";
import {
  changesOf,
  checkPlacement,
  isFixed,
  missionAt,
  placedWeeks,
  setSlot,
  slotKey,
  type Draft,
} from "@/features/schedule/draft";
import { setDragGhost } from "@/features/schedule/dragGhost";
import { missionQueryKeys } from "@/features/missions/types";
import {
  missingMessage,
  rejectMessage,
  SCHEDULE_MSG,
  secretMessage,
} from "@/features/schedule/messages";
import {
  SECRET_SLOT_VISIBLE,
  SEASON_STATUS_LABEL,
  SLOT_LABEL,
  SLOTS,
  scheduleQueryKeys,
  type ScheduleCandidate,
  type ScheduleMission,
  type ScheduleWeek,
  type SlotName,
} from "@/features/schedule/types";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { formatDayMonth } from "@/lib/format";
import { useUrlState } from "@/lib/list/use-url-state";
import { msgButtons, requireMsg } from "@/lib/messages";
import { MissionPickerDialog } from "./MissionPickerDialog";
import { MissionPreviewDialog } from "./MissionPreviewDialog";
import styles from "./schedule.module.css";

/** Nhiệm vụ đang được cầm: kéo từ danh sách bên phải, hoặc từ một ô (đổi chỗ). */
type Held = { mission: ScheduleMission; from?: { weekId: number; slot: SlotName } };

const DRAG_TYPE = "application/x-gotogether-mission";
const toMission = (c: ScheduleCandidate): ScheduleMission => ({
  id: c.id,
  code: c.code,
  title: c.title,
  difficulty: c.difficulty,
  points: c.points,
});
const diff = (d: SlotName) => d.toLowerCase() as Difficulty;

/** Lọc nhiệm vụ theo đã xếp vào lịch hay chưa. */
const PLACEMENTS = ["all", "placed", "unplaced"] as const;

/** ADM-05 Lịch nhiệm vụ: lưới tuần × 3 chỗ, kéo nhiệm vụ từ kho vào rồi Lưu lịch. */
export function ScheduleScreen() {
  const queryClient = useQueryClient();
  const router = useRouter();
  const canEditCities = useCan("ADM-18");
  const canEditSeasons = useCan("ADM-19");
  // Thành phố, mùa, bộ lọc nằm trên URL; lịch chưa lưu thì không
  const [search, setUrl] = useUrlState();
  const [draft, setDraft] = useState<Draft>({});
  const [held, setHeld] = useState<Held | null>(null);
  const [over, setOver] = useState<string | null>(null);
  const [preview, setPreview] = useState<ScheduleMission | null>(null);
  /** Ô đang chọn nhiệm vụ bằng dấu + */
  const [picking, setPicking] = useState<{ week: ScheduleWeek; slot: SlotName } | null>(null);
  const [keyword, setKeyword] = useState(search.get("q") ?? "");
  // Ngừng gõ mới ghi: Safari giới hạn số lần đổi URL
  useEffect(() => {
    const timer = setTimeout(() => setUrl({ q: keyword.trim() }), 300);
    return () => clearTimeout(timer);
  }, [keyword, setUrl]);
  const difficulty = SLOTS.find((s) => s === search.get("difficulty")) ?? "";
  /** Lọc theo đã xếp vào lịch hay chưa (chỉ lọc trên máy, theo bản nháp đang xem). */
  const placement = PLACEMENTS.find((p) => p === search.get("placement")) ?? "all";
  // Đổi mùa / thành phố khi còn thay đổi chưa lưu thì hỏi trước (MSG-A26-12)
  const [pendingSelect, setPendingSelect] = useState<(() => void) | null>(null);
  const [confirmingSave, setConfirmingSave] = useState(false);
  const [showPast, setShowPast] = useState(true);

  const seasons = useQuery({
    queryKey: scheduleQueryKeys.seasons,
    queryFn: () => unwrap(api.GET("/admin/schedule/seasons")),
  });
  // Vai trò Nội dung xem được danh mục thành phố (ADM-18:VIEW)
  const cities = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });

  // Ô 1: mặc định mùa đang chạy, không có thì mùa sắp diễn ra gần nhất, không thì mùa mới nhất
  // Mỗi thành phố một mùa riêng (QĐ-77) nên chọn thành phố trước, ô mùa chỉ liệt kê mùa của nó
  const cityParam = Number(search.get("cityId"));
  const cityId = (cities.data?.find((c) => c.id === cityParam) ?? cities.data?.[0])?.id ?? null;
  // Mùa đã kết thúc không còn gì để xếp nên không liệt kê
  const list = (seasons.data ?? []).filter(
    (s) => s.cityId === cityId && s.status !== "ENDED" && s.status !== "FINALIZED",
  );
  const defaultSeason =
    list.find((s) => s.status === "RUNNING") ??
    [...list].reverse().find((s) => s.status === "UPCOMING") ??
    list.find((s) => s.status === "DRAFT") ??
    list[0];
  const seasonParam = Number(search.get("seasonId"));
  const seasonId = (list.find((s) => s.id === seasonParam) ?? defaultSeason)?.id ?? null;

  const ready = seasonId !== null && cityId !== null;
  const grid = useQuery({
    queryKey: scheduleQueryKeys.grid(seasonId ?? 0, cityId ?? 0),
    enabled: ready,
    // Sửa nhiệm vụ ở tab khác rồi quay lại: tải lại ngay, không chờ hết hạn
    staleTime: 0,
    queryFn: () =>
      unwrap(
        api.GET("/admin/schedule", { params: { query: { seasonId: seasonId!, cityId: cityId! } } }),
      ),
  });
  const candidates = useQuery({
    queryKey: [...scheduleQueryKeys.missions(seasonId ?? 0, cityId ?? 0), keyword, difficulty],
    enabled: ready,
    staleTime: 0,
    queryFn: () =>
      unwrap(
        api.GET("/admin/schedule/missions", {
          params: {
            query: {
              seasonId: seasonId!,
              cityId: cityId!,
              q: keyword || undefined,
              difficulty: (difficulty || undefined) as SlotName | undefined,
            },
          },
        }),
      ),
  });

  // Điểm của từng độ khó (tham số ADM-22) để hiện nổi bật ở đầu cột
  const options = useQuery({
    queryKey: missionQueryKeys.options,
    queryFn: () => unwrap(api.GET("/admin/missions/options")),
  });
  const slotPoints: Record<SlotName, number | undefined> = {
    EASY: options.data?.pointsEasy,
    MEDIUM: options.data?.pointsMedium,
    HARD: options.data?.pointsHard,
  };

  const city = cities.data?.find((c) => c.id === cityId);
  // Nhiệm vụ vừa sửa ở tab khác (tên, mã, điểm): ô chưa lưu lấy bản mới nhất từ danh sách
  const viewDraft = useMemo(() => {
    const latest = new Map((candidates.data ?? []).map((c) => [c.id, c]));
    return Object.fromEntries(
      Object.entries(draft).map(([key, m]) => {
        const c = m && latest.get(m.id);
        return [key, m && c ? { ...m, code: c.code, title: c.title, points: c.points } : m];
      }),
    ) as Draft;
  }, [draft, candidates.data]);
  const changes = useMemo(() => changesOf(draft), [draft]);
  const dirty = changes.length > 0;
  const placed = useMemo(
    () => (grid.data ? placedWeeks(grid.data, viewDraft) : new Map<number, number>()),
    [grid.data, viewDraft],
  );

  const shown = useMemo(
    () =>
      (candidates.data ?? []).filter(
        (c) => placement === "all" || (placement === "placed") === (placed.get(c.id) !== undefined),
      ),
    [candidates.data, placed, placement],
  );

  const save = useMutation({
    mutationFn: () =>
      unwrap(
        api.PUT("/admin/schedule", {
          body: { seasonId: seasonId!, cityId: cityId!, changes },
        }),
      ),
    onSuccess: (data) => {
      queryClient.setQueryData(scheduleQueryKeys.grid(seasonId!, cityId!), data);
      void queryClient.invalidateQueries({ queryKey: scheduleQueryKeys.all });
      void queryClient.invalidateQueries({ queryKey: missionQueryKeys.all });
      setDraft({});
      toast({ tone: "success", title: "Đã lưu lịch." });
    },
    onSettled: () => setConfirmingSave(false),
    onError: (error) => {
      // MSG-A05-01, 03, 04, 07 từ máy chủ; mất mạng / 5xx / hết phiên đã báo chung (E3), giữ nguyên bản nháp
      if (isBusinessError(error)) {
        toast({ tone: "danger", title: error.displayMessage ?? "Không lưu được lịch." });
        // Lưới có thể đã đổi (tuần vừa phát hành): tải lại để thấy trạng thái thật
        void queryClient.invalidateQueries({ queryKey: scheduleQueryKeys.all });
      }
    },
  });

  // BR-03: thêm vào tuần đang chạy thì hiện ngay trên app và không đổi lại được, hỏi trước
  const fillsRunningWeek = changes.some((c) =>
    grid.data?.weeks.some((w) => w.id === c.weekId && w.addOnly),
  );
  const fill = requireMsg(SCHEDULE_MSG.confirmFill);
  const [fillCancel = "", fillConfirm = ""] = msgButtons(fill);

  const guarded = (action: () => void) => {
    if (dirty) setPendingSelect(() => action);
    else action();
  };
  const resetEditing = () => {
    setDraft({});
    setHeld(null);
  };

  // AC-01: thả hoặc chọn rồi bấm vào ô; báo ngay MSG-A05-01 / 03 / 04
  const place = (week: ScheduleWeek, slot: SlotName, what: Held) => {
    if (!grid.data) return;
    const check = checkPlacement(grid.data, draft, { week, slot }, what.mission, what.from);
    if (!check.ok) {
      toast({ tone: "danger", title: rejectMessage(check) });
      return;
    }
    let next = draft;
    if (what.from) next = setSlot(next, grid.data, what.from.weekId, what.from.slot, null);
    next = setSlot(next, grid.data, week.id, slot, what.mission);
    setDraft(next);
    setHeld(null);
  };
  // AC-02: gỡ
  const remove = (week: ScheduleWeek, slot: SlotName) =>
    grid.data && setDraft(setSlot(draft, grid.data, week.id, slot, null));

  const seasonOptions = list.map((s) => ({
    value: String(s.id),
    label: `${s.name} (${SEASON_STATUS_LABEL[s.status]})`,
  }));
  const cityOptions = (cities.data ?? []).map((c) => ({ value: String(c.id), label: c.name }));
  const leave = requireMsg("MSG-A26-12");
  const [leaveCancel = "", leaveConfirm = ""] = msgButtons(leave);

  // E2: chỗ trống gần giờ phát hành (tính cả thay đổi chưa lưu)
  const warnings = (grid.data?.weeks ?? []).flatMap((w) =>
    w.slots
      .filter((s) => s.warning && !missionAt(w, s.slot, viewDraft))
      .map((s) => missingMessage(w.weekNo, city?.name ?? "", SLOT_LABEL[s.slot])),
  );

  // Tiến độ cả mùa: số chỗ đã có nhiệm vụ trên tổng số chỗ (tính cả thay đổi chưa lưu)
  const weeks = grid.data?.weeks ?? [];
  const totalSlots = weeks.length * SLOTS.length;
  const filledSlots = weeks.reduce(
    (n, w) => n + SLOTS.filter((s) => missionAt(w, s, viewDraft)).length,
    0,
  );

  // Tuần đã kết thúc (chỉ xem), ẩn / hiện bằng một dòng ở đầu lưới
  const past = weeks.filter((w) => w.locked);
  const pastRange =
    past.length === 1
      ? `Tuần ${past[0]!.weekNo}`
      : `Tuần ${past[0]?.weekNo}–${past[past.length - 1]?.weekNo}`;

  const loading = seasons.isLoading || cities.isLoading || (ready && grid.isLoading);
  const noCity = cities.isSuccess && cities.data.length === 0;
  const noSeason = seasons.isSuccess && cityId !== null && list.length === 0;
  // Không tải được một trong ba thì lưới không có gì để hiện: báo lỗi và cho tải lại
  const failed = [cities, seasons, grid].find((q) => q.isError && !q.data);

  return (
    <>
      <UnsavedChangesGuard dirty={dirty} />
      <PageHeader
        title="Lịch nhiệm vụ"
        description="Xếp nhiệm vụ Sẵn sàng vào 3 chỗ Dễ / Vừa / Khó của từng tuần. Tuần tự phát hành lúc 00:00:00 ngày đầu tuần; tuần đang chạy chỉ thêm vào chỗ còn trống, tuần đã qua chỉ xem."
        actions={
          <Button
            icon="check"
            disabled={!dirty}
            loading={save.isPending}
            onClick={() => (fillsRunningWeek ? setConfirmingSave(true) : save.mutate())}
          >
            Lưu lịch
          </Button>
        }
      />
      <div className={styles.page}>
        <FilterGrid>
          <Select
            label="Thành phố"
            placeholder={listPlaceholder(cities, "Chọn thành phố")}
            emptyText={listEmptyText(cities, "Chưa có thành phố nào")}
            options={cityOptions}
            value={cityId === null ? "" : String(cityId)}
            onValueChange={(v) =>
              guarded(() => {
                resetEditing();
                setUrl({ cityId: v, seasonId: undefined });
              })
            }
          />

          <Select
            label="Mùa"
            placeholder={listPlaceholder(seasons, "Chọn mùa")}
            emptyText={listEmptyText(
              seasons,
              cityId === null ? "Chọn thành phố trước" : "Thành phố này chưa có mùa để xếp lịch",
            )}
            options={seasonOptions}
            value={seasonId === null ? "" : String(seasonId)}
            onValueChange={(v) =>
              guarded(() => {
                resetEditing();
                // Ghi cả thành phố để link gửi đi mở đúng mùa này
                setUrl({ cityId: String(cityId), seasonId: v });
              })
            }
          />

          <FilterWide>
            {totalSlots > 0 && (
              <div
                className={styles.progress}
                title="Số chỗ đã có nhiệm vụ trên tổng số chỗ của mùa"
              >
                <span>
                  <strong>{filledSlots}</strong>/{totalSlots} chỗ đã xếp
                  {dirty && <span className={styles.unsaved}> · {changes.length} ô chưa lưu</span>}
                </span>
                <span className={styles.bar} aria-hidden>
                  <span style={{ width: `${(filledSlots / totalSlots) * 100}%` }} />
                </span>
              </div>
            )}
          </FilterWide>
        </FilterGrid>

        {warnings.length > 0 && (
          <Banner tone="danger">
            {warnings.slice(0, 3).join(" ")}
            {warnings.length > 3 ? ` Và ${warnings.length - 3} chỗ khác.` : ""}
          </Banner>
        )}

        {noCity ? (
          <div className={styles.emptyPanel}>
            <EmptyState
              icon="pin"
              title="Chưa có thành phố nào"
              description={
                canEditCities
                  ? "Thêm thành phố ở Danh mục, tạo mùa cho thành phố đó, rồi quay lại xếp nhiệm vụ."
                  : "Nhờ Quản trị viên thêm thành phố và tạo mùa, rồi quay lại xếp nhiệm vụ."
              }
              action={
                canEditCities && (
                  <Button onClick={() => router.push("/catalog/cities")}>
                    Mở Danh mục thành phố
                  </Button>
                )
              }
            />
          </div>
        ) : noSeason ? (
          <div className={styles.emptyPanel}>
            <EmptyState
              icon="calendar"
              title={`${city?.name ?? "Thành phố"} chưa có mùa để xếp lịch`}
              description={
                canEditSeasons
                  ? "Tạo mùa cho thành phố này ở màn Mùa chơi, rồi quay lại xếp nhiệm vụ."
                  : "Nhờ Quản trị viên tạo mùa cho thành phố này, rồi quay lại xếp nhiệm vụ."
              }
              action={
                canEditSeasons && (
                  <Button onClick={() => router.push("/seasons")}>Mở Mùa chơi</Button>
                )
              }
            />
          </div>
        ) : (
          <div className={styles.layout}>
            <section
              className={styles.grid}
              aria-label="Lưới tuần"
              data-secret={SECRET_SLOT_VISIBLE ? "" : undefined}
            >
              <div className={`${styles.row} ${styles.head}`} aria-hidden>
                <span className={styles.headWeek}>Tuần</span>
                {SLOTS.map((slot) => (
                  <span key={slot} className={styles.headSlot} data-diff={diff(slot)}>
                    <span className={styles.headLabel}>{SLOT_LABEL[slot]}</span>
                    {slotPoints[slot] !== undefined && (
                      <span className={styles.pts} data-diff={diff(slot)}>
                        +{slotPoints[slot]}
                      </span>
                    )}
                  </span>
                ))}
                {SECRET_SLOT_VISIBLE && (
                  <span className={styles.headSecret} title="Phát triển sau">
                    <Icon name="lock" size={16} />
                    Bí mật
                  </span>
                )}
              </div>
              {loading && (
                <div className={styles.skeletonRows}>
                  {Array.from({ length: 5 }, (_, i) => (
                    <Skeleton key={i} height={72} radius="var(--radius-md)" />
                  ))}
                </div>
              )}
              {/* E3: lỗi đã báo bằng toast; còn dữ liệu cũ thì cứ hiện */}
              {failed && (
                <LoadError
                  message={errorMessageOf(failed.error)}
                  onRetry={() => void failed.refetch()}
                />
              )}
              {past.length > 0 && (
                <button
                  type="button"
                  className={styles.pastToggle}
                  aria-expanded={showPast}
                  onClick={() => setShowPast((v) => !v)}
                >
                  <Icon name="chevron-right" size={16} />
                  {showPast ? "Ẩn" : "Hiện"} {past.length} tuần đã qua ({pastRange})
                </button>
              )}
              {(showPast ? weeks : weeks.filter((w) => !w.locked)).map((week) => (
                <div
                  className={styles.row}
                  key={week.id}
                  data-locked={week.locked ? "" : undefined}
                  data-running={week.addOnly ? "" : undefined}
                >
                  <div className={styles.weekLabel}>
                    <span className={styles.weekNo}>Tuần {week.weekNo}</span>
                    <span className={styles.weekDates}>
                      {formatDayMonth(week.startAt)} – {formatDayMonth(week.endAt)}
                    </span>
                    <WeekStatus week={week} draft={viewDraft} />
                  </div>
                  {SLOTS.map((slot) => {
                    const key = slotKey(week.id, slot);
                    const mission = missionAt(week, slot, viewDraft);
                    const warning = !mission && !!week.slots.find((s) => s.slot === slot)?.warning;
                    const fixed = isFixed(week, slot);
                    // Đang cầm nhiệm vụ: các ô nhận được nổi màu và ghi "Thả vào đây"
                    const accept =
                      !!held &&
                      !fixed &&
                      held.mission.difficulty === slot &&
                      !(held.from?.weekId === week.id && held.from.slot === slot);
                    // Các ô còn lại mờ đi, trừ ô đang được cầm lên
                    const source = held?.from?.weekId === week.id && held.from.slot === slot;
                    const reject = held && !accept && !source ? "" : undefined;
                    const dropLabel = accept && (
                      <span className={styles.dropLabel}>Thả vào đây</span>
                    );
                    const attrs = {
                      [`data-${diff(slot)}`]: "",
                      "data-accept": accept ? "" : undefined,
                      // Tuần đã qua mới xám; ô cố định của tuần đang chạy vẫn có màu như tuần sau
                      "data-locked": week.locked ? "" : undefined,
                      "data-fixed": fixed ? "" : undefined,
                      "data-warning": warning ? "" : undefined,
                      "data-drop": over === key ? "" : undefined,
                      "data-reject": reject,
                    };
                    const dropProps = fixed
                      ? {}
                      : {
                          onDragOver: (e: React.DragEvent) => {
                            e.preventDefault();
                            setOver(key);
                          },
                          onDragLeave: (e: React.DragEvent) => {
                            // Rê sang chữ bên trong ô thì vẫn là đang ở ô đó
                            if (e.currentTarget.contains(e.relatedTarget as Node | null)) return;
                            setOver((o) => (o === key ? null : o));
                          },
                          onDrop: (e: React.DragEvent) => {
                            e.preventDefault();
                            setOver(null);
                            if (held) place(week, slot, held);
                          },
                        };
                    if (mission) {
                      return (
                        <div
                          key={slot}
                          className={styles.cell}
                          draggable={!fixed}
                          onDragStart={(e) => {
                            setDragGhost(e);
                            e.dataTransfer.setData(DRAG_TYPE, String(mission.id));
                            setHeld({ mission, from: { weekId: week.id, slot } });
                          }}
                          onDragEnd={() => {
                            setHeld(null);
                            setOver(null);
                          }}
                          // AC-04: bấm vào đâu trên thẻ cũng xem chi tiết
                          onClick={() => setPreview(mission)}
                          {...attrs}
                          {...dropProps}
                        >
                          <span className={styles.cellTop}>
                            {/* Nút để mở bằng bàn phím; cú bấm nổi lên thẻ */}
                            <button type="button" className={styles.code}>
                              {mission.code}
                            </button>
                          </span>
                          <span className={styles.cellTitle}>{mission.title}</span>
                          {!fixed && (
                            <button
                              type="button"
                              className={styles.remove}
                              aria-label={`Gỡ ${mission.title} khỏi tuần ${week.weekNo}, ${SLOT_LABEL[slot]}`}
                              onClick={(e) => {
                                e.stopPropagation();
                                remove(week, slot);
                              }}
                            >
                              <Icon name="close" size={16} />
                            </button>
                          )}
                          {dropLabel}
                        </div>
                      );
                    }
                    return (
                      <button
                        key={slot}
                        type="button"
                        className={styles.cell}
                        data-empty=""
                        disabled={fixed}
                        aria-label={`Tuần ${week.weekNo}, ${SLOT_LABEL[slot]}: trống`}
                        title={
                          warning
                            ? missingMessage(week.weekNo, city?.name ?? "", SLOT_LABEL[slot])
                            : undefined
                        }
                        onClick={() =>
                          held ? place(week, slot, held) : setPicking({ week, slot })
                        }
                        {...attrs}
                        {...dropProps}
                      >
                        {fixed ? (
                          <span className={styles.cellHint}>Không có nhiệm vụ</span>
                        ) : (
                          <>
                            <span className={styles.cellHint}>
                              <Icon name={warning ? "warning" : "plus"} size={16} />
                              Thêm nhiệm vụ
                            </span>
                            <span className={styles.dragHint}>hoặc kéo thả vào đây</span>
                          </>
                        )}
                        {dropLabel}
                      </button>
                    );
                  })}
                  {/* BR-07, V-02: chỗ Bí mật khóa ở MVP, đang ẩn (SECRET_SLOT_VISIBLE) */}
                  {SECRET_SLOT_VISIBLE && (
                    <button
                      type="button"
                      className={styles.secret}
                      title="Phát triển sau"
                      aria-label="Chỗ Bí mật: phát triển sau"
                      onClick={() => toast({ tone: "info", title: secretMessage() })}
                    >
                      <Icon name="lock" size={20} />
                    </button>
                  )}
                </div>
              ))}
            </section>

            <aside className={styles.side} aria-label="Nhiệm vụ Sẵn sàng">
              <h2 className={styles.sideTitle}>
                Nhiệm vụ Sẵn sàng
                {candidates.data && <span className={styles.sideCount}>{shown.length}</span>}
              </h2>
              <div className={styles.sideFilters}>
                <Input
                  label="Tìm"
                  placeholder="Tên hoặc mã"
                  value={keyword}
                  onChange={(e) => setKeyword(e.target.value)}
                />
                <Select
                  label="Độ khó"
                  placeholder="Tất cả"
                  clearable
                  options={SLOTS.map((s) => ({ value: s, label: SLOT_LABEL[s] }))}
                  value={difficulty}
                  onValueChange={(v) => setUrl({ difficulty: v })}
                />
                <Select
                  label="Trạng thái"
                  options={[
                    { value: "all", label: "Tất cả" },
                    { value: "placed", label: "Đã xếp" },
                    { value: "unplaced", label: "Chưa xếp" },
                  ]}
                  value={placement}
                  onValueChange={(v) => setUrl({ placement: v === "all" ? undefined : v })}
                />
              </div>
              {candidates.isLoading && <Skeleton height={64} radius="var(--radius-md)" />}
              {candidates.data && shown.length === 0 && (
                <p className={styles.itemAddress}>
                  Không có nhiệm vụ Sẵn sàng nào khớp. Tạo hoặc đổi bộ lọc ở Kho nhiệm vụ.
                </p>
              )}
              <ul className={styles.list}>
                {shown.map((c) => {
                  const weekNo = placed.get(c.id);
                  return (
                    <li key={c.id}>
                      <div
                        className={styles.item}
                        data-placed={weekNo === undefined ? undefined : ""}
                        draggable={weekNo === undefined}
                        onClick={() => setPreview(toMission(c))}
                        onDragStart={(e) => {
                          setDragGhost(e);
                          e.dataTransfer.setData(DRAG_TYPE, String(c.id));
                          setHeld({ mission: toMission(c) });
                        }}
                        onDragEnd={() => {
                          setHeld(null);
                          setOver(null);
                        }}
                      >
                        <span className={styles.itemMeta}>
                          <button type="button" className={styles.code}>
                            {c.code}
                          </button>
                          <DifficultyBadge
                            difficulty={diff(c.difficulty)}
                            points={`+${c.points}`}
                          />
                        </span>
                        <span className={styles.itemTitle}>{c.title}</span>
                        {c.address && <span className={styles.itemAddress}>{c.address}</span>}
                        {weekNo !== undefined && (
                          <span className={styles.itemPlaced}>
                            <Icon name="check" size={16} />
                            Đã xếp ở tuần {weekNo}
                          </span>
                        )}
                      </div>
                    </li>
                  );
                })}
              </ul>
            </aside>
          </div>
        )}
      </div>

      {picking && ready && (
        <MissionPickerDialog
          seasonId={seasonId}
          cityId={cityId}
          weekNo={picking.week.weekNo}
          slot={picking.slot}
          placed={placed}
          onClose={() => setPicking(null)}
          onPick={(c) => {
            place(picking.week, picking.slot, { mission: toMission(c) });
            setPicking(null);
          }}
        />
      )}

      {preview && <MissionPreviewDialog mission={preview} onClose={() => setPreview(null)} />}

      {confirmingSave && (
        <ConfirmDialog
          open
          onOpenChange={(o) => !o && !save.isPending && setConfirmingSave(false)}
          title={fill.title}
          description={fill.body}
          cancelLabel={fillCancel}
          confirmLabel={fillConfirm}
          loading={save.isPending}
          onConfirm={() => save.mutate()}
        />
      )}

      {pendingSelect && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(o) => !o && setPendingSelect(null)}
          title={leave.title}
          description={leave.body}
          cancelLabel={leaveCancel}
          confirmLabel={leaveConfirm}
          onConfirm={() => {
            pendingSelect();
            setPendingSelect(null);
          }}
        />
      )}
    </>
  );
}

/** Dòng trạng thái dưới ngày của tuần: đã qua, đang chạy, đã xếp mấy trên 3 chỗ. */
function WeekStatus({ week, draft }: { week: ScheduleWeek; draft: Draft }) {
  if (week.locked) return <span className={styles.chip}>Đã qua · chỉ xem</span>;
  const filled = SLOTS.filter((s) => missionAt(week, s, draft)).length;
  const full = filled === SLOTS.length;
  return (
    <>
      {week.addOnly && <span className={styles.running}>Đang chạy</span>}
      {!full && (
        <span className={styles.chip}>
          {filled}/{SLOTS.length} đã xếp
        </span>
      )}
      {full && !week.addOnly && (
        <span className={styles.chip} data-tone="full">
          <Icon name="check" size={16} />
          Đủ {SLOTS.length}/{SLOTS.length}
        </span>
      )}
    </>
  );
}
