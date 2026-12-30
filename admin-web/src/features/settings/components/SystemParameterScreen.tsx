"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import Link from "next/link";
import { useState } from "react";
import { UnsavedChangesGuard } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { LoadError } from "@/components/data";
import { PageHeader } from "@/components/layout";
import {
  Button,
  Card,
  ConfirmDialog,
  Icon,
  Input,
  Skeleton,
  Switch,
  TabPanel,
  Tabs,
  Textarea,
  toast,
} from "@/components/ui";
import { toVnLocal, vnLocalToIso, formatVnDateTime } from "@/lib/effective-time";
import { auditLogHref } from "@/features/audit/link";
import { DueDataPanel } from "@/features/operations/components/DueDataPanel";
import { DUE_DATA_TAB } from "@/features/operations/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf, isBusinessError } from "@/lib/http";
import { useUrlState } from "@/lib/list/use-url-state";
import {
  outOfRangeMsg,
  overLimitMsg,
  SETTINGS_MSG,
  settingsConfirm,
} from "@/features/settings/messages";
import { requireMsg } from "@/lib/messages";
import {
  GROUP_LABELS,
  KEY,
  labelOf,
  parseWords,
  PLATFORMS,
  settingsQueryKey,
  unitOf,
  type Parameter,
  type SystemParameters,
} from "@/features/settings/types";
import styles from "./settings.module.css";

const WORD_LISTS = [
  { id: "reservedUsernames", label: "Tên đăng nhập dành riêng" },
  { id: "bannedWords", label: "Từ cấm" },
] as const;

type WordListId = (typeof WORD_LISTS)[number]["id"];

/** ADM-22: sửa trực tiếp trên bảng, một nút "Lưu" cho mọi thay đổi (AC-01). */
export function SystemParameterScreen() {
  const query = useQuery({
    queryKey: settingsQueryKey,
    queryFn: () => unwrap(api.GET("/admin/system-parameters")),
  });

  if (query.data) return <SettingsForm data={query.data} />;
  return (
    <>
      <PageHeader title="Tham số hệ thống" />
      {query.error ? (
        <LoadError message={errorMessageOf(query.error)} onRetry={() => void query.refetch()} />
      ) : (
        <Skeleton width="100%" height={420} />
      )}
    </>
  );
}

function SettingsForm({ data }: { data: SystemParameters }) {
  const queryClient = useQueryClient();
  // Chỉ giữ ô đã sửa; chưa sửa thì đọc giá trị đang lưu
  const [draft, setDraft] = useState<Record<string, string>>({});
  const [words, setWords] = useState<Partial<Record<WordListId, string>>>({});
  const [step, setStep] = useState<"save" | "maintenance" | null>(null);
  // ADM-02 “Việc cần làm” mở thẳng tab Dọn dữ liệu (?tab=DUE_DATA)
  const [search, setUrl] = useUrlState();
  const tab = search.get("tab");

  const byKey = new Map(data.parameters.map((p) => [p.key, p]));
  const valueOf = (key: string) => draft[key] ?? byKey.get(key)?.value ?? "";
  const set = (key: string, value: string) => setDraft((d) => ({ ...d, [key]: value }));

  const changes = data.parameters
    .filter((p) => draft[p.key] !== undefined && draft[p.key]!.trim() !== p.value)
    .map((p) => ({ param: p, value: draft[p.key]!.trim() }));
  const changedWords = WORD_LISTS.filter(
    ({ id }) =>
      words[id] !== undefined && parseWords(words[id]!).join("\n") !== data[id].join("\n"),
  );
  const dirty = changes.length > 0 || changedWords.length > 0;

  // V-05, V-06: cặp tham số không khớp nhau → MSG-A22-08, MSG-A22-11
  const changedKeys = new Set(changes.map((c) => c.param.key));
  const conflicts = data.parameters.flatMap((p) => {
    const limit = p.limitKey ? byKey.get(p.limitKey) : undefined;
    const value = valueOf(p.key).trim();
    const max = limit && valueOf(limit.key).trim();
    if (!limit || !max || !/^\d+$/.test(value) || !/^\d+$/.test(max)) return [];
    if (p.limitStrict ? Number(value) < Number(max) : Number(value) <= Number(max)) return [];
    const names = [labelOf(p.description), labelOf(limit.description)] as const;
    return [{ keys: [p.key, limit.key], text: overLimitMsg(...names, max, !!p.limitStrict) }];
  });

  // V-01 → MSG-A22-02
  const rangeErrorOf = (p: Parameter) => {
    if (p.type !== "INT") return undefined;
    const value = valueOf(p.key).trim();
    const min = p.min ?? 0;
    const max = p.max ?? Number.MAX_SAFE_INTEGER;
    const ok = /^\d+$/.test(value) && Number(value) >= min && Number(value) <= max;
    return ok ? undefined : outOfRangeMsg(min, max);
  };
  // Báo ở cả hai dòng của cặp, vì chúng có thể nằm ở hai tab
  const conflictOf = (p: Parameter) => conflicts.find((c) => c.keys.includes(p.key))?.text;
  // Giá trị đã lưu từ trước mà lệch thì chỉ báo, không chặn lưu tham số khác
  const invalid =
    data.parameters.some((p) => rangeErrorOf(p)) ||
    conflicts.some((c) => c.keys.some((key) => changedKeys.has(key)));

  const enablingMaintenance = changes.some(
    (c) => c.param.key === KEY.maintenance && c.value === "true",
  );
  const onlyMaintenance = enablingMaintenance && changes.length === 1 && changedWords.length === 0;

  const save = useMutation({
    mutationFn: () =>
      unwrap(
        api.PUT("/admin/system-parameters", {
          body: {
            changes: changes.map((c) => ({ key: c.param.key, value: c.value })),
            ...Object.fromEntries(changedWords.map(({ id }) => [id, parseWords(words[id]!)])),
          },
        }),
      ),
    onSuccess: (saved) => {
      queryClient.setQueryData(settingsQueryKey, saved);
      setDraft({});
      setWords({});
      setStep(null);
      toast({ tone: "success", title: requireMsg(SETTINGS_MSG.saved).body });
    },
    onError: (error) => {
      setStep(null);
      if (isBusinessError(error)) toast({ tone: "danger", title: errorMessageOf(error) });
    },
  });

  const show = (p: Parameter, value: string) => {
    if (p.type === "BOOLEAN") return value === "true" ? "Bật" : "Tắt";
    if (value === "") return "(trống)";
    if (p.type === "TIMESTAMP") return formatVnDateTime(value);
    const unit = unitOf(p.key);
    return unit ? `${value} ${unit}` : value;
  };

  // MSG-A22-01 cho từng thay đổi: "{tham số}: {cũ} → {mới}"
  const summary = [
    ...changes.map((c) => ({
      id: c.param.key,
      text: `${labelOf(c.param.description)}: ${show(c.param, c.param.value)} → ${show(c.param, c.value)}`,
    })),
    ...changedWords.map(({ id, label }) => ({
      id,
      text: `${label}: ${data[id].length} từ → ${parseWords(words[id]!).length} từ`,
    })),
  ];

  const saveConfirm = settingsConfirm("confirmSave");
  const maintenanceConfirm = settingsConfirm("confirmMaintenance");
  // Nội dung MSG-A22-01 gồm dòng thay đổi (liệt kê riêng) và câu hệ quả
  const consequence = saveConfirm.body.slice(saveConfirm.body.indexOf(". ") + 2);

  const groups = Object.entries(GROUP_LABELS).map(([code, label]) => ({
    code,
    label,
    items: data.parameters.filter((p) => p.group === code),
  }));
  const endAt = valueOf(KEY.maintenanceEnd);

  // Chia tab theo nhóm; chấm báo tab có thay đổi chưa lưu, vì một nút "Lưu" dùng cho mọi tab
  const changedGroups = new Set([
    ...changes.map((c) => c.param.group),
    ...(changedWords.length > 0 ? ["WORDS"] : []),
  ]);
  const tabs = [
    ...groups.map((g) => ({ id: g.code, label: g.label })),
    { id: "WORDS", label: "Danh sách từ" },
    { id: "APP_VERSION", label: "Bảo trì và phiên bản" },
    // Luồng chính bước 4 (QĐ-82): khối riêng, không dùng nút “Lưu”
    { id: DUE_DATA_TAB, label: "Dọn dữ liệu" },
  ].map((t) => ({ ...t, changed: changedGroups.has(t.id) }));
  const activeTab = tabs.some((t) => t.id === tab) ? (tab as string) : (tabs[0]?.id ?? "");

  return (
    <>
      <UnsavedChangesGuard dirty={dirty} />
      <PageHeader
        title="Tham số hệ thống"
        description="Chỉnh quy tắc mà không cần sửa code. Giá trị mới áp dụng cho lệnh gọi kế tiếp."
        actions={
          <>
            {dirty && (
              <Button
                variant="secondary"
                onClick={() => {
                  setDraft({});
                  setWords({});
                }}
              >
                Bỏ thay đổi
              </Button>
            )}
            <Button
              disabled={!dirty || invalid}
              onClick={() => setStep(onlyMaintenance ? "maintenance" : "save")}
            >
              Lưu
            </Button>
          </>
        }
      />

      <Tabs
        label="Nhóm tham số"
        items={tabs}
        value={activeTab}
        onValueChange={(v) => setUrl({ tab: v })}
      >
        {groups.map((g) => (
          <TabPanel key={g.code} value={g.code}>
            <Card>
              <table className={styles.table}>
                <thead>
                  <tr>
                    <th>Tham số</th>
                    <th className={styles.valueCol}>Giá trị</th>
                    <th className={styles.defaultCol}>Mặc định</th>
                    <th className={styles.rangeCol}>Cho phép</th>
                  </tr>
                </thead>
                <tbody>
                  {g.items.map((p) => {
                    const error = rangeErrorOf(p);
                    const conflict = conflictOf(p);
                    const label = labelOf(p.description);
                    return (
                      <tr key={p.key} data-changed={valueOf(p.key) !== p.value || undefined}>
                        <td>
                          {label}
                          <Link
                            href={auditLogHref("SYSTEM_PARAMETER", p.key)}
                            className={styles.history}
                            aria-label={`Xem nhật ký: ${label}`}
                            title="Xem nhật ký"
                          >
                            <Icon name="clock" size={16} />
                          </Link>
                          {/* Câu dài nên nằm dưới tên, không nằm trong cột giá trị hẹp */}
                          {conflict && (
                            <span className={styles.error} role="alert">
                              {conflict}
                            </span>
                          )}
                        </td>
                        <td>
                          <span className={styles.value}>
                            <input
                              className={styles.number}
                              inputMode="numeric"
                              aria-label={label}
                              aria-invalid={!!(error ?? conflict)}
                              value={valueOf(p.key)}
                              onChange={(e) => set(p.key, e.target.value)}
                            />
                            <span className={styles.muted}>{unitOf(p.key)}</span>
                          </span>
                          {error && (
                            <span className={styles.error} role="alert">
                              {error}
                            </span>
                          )}
                        </td>
                        <td>
                          <span className={styles.muted}>{p.defaultValue}</span>
                          {/* A1: về mặc định rồi lưu */}
                          {valueOf(p.key) !== p.defaultValue && (
                            <button
                              type="button"
                              className={styles.reset}
                              aria-label={`Về mặc định: ${label}`}
                              onClick={() => set(p.key, p.defaultValue)}
                            >
                              Về mặc định
                            </button>
                          )}
                        </td>
                        <td className={styles.muted}>
                          {p.min}–{p.max}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </Card>
          </TabPanel>
        ))}

        <TabPanel value="WORDS">
          <Card>
            <div className={styles.pair}>
              {WORD_LISTS.map(({ id, label }) => (
                <Textarea
                  key={id}
                  id={id}
                  label={label}
                  hint="Mỗi dòng một từ, không phân biệt hoa thường."
                  rows={8}
                  value={words[id] ?? data[id].join("\n")}
                  onChange={(e) => setWords((w) => ({ ...w, [id]: e.target.value }))}
                />
              ))}
            </div>
          </Card>
        </TabPanel>

        <TabPanel value="APP_VERSION">
          <Card className={styles.narrow}>
            <div className={styles.column}>
              <Switch
                label="Chế độ bảo trì"
                checked={valueOf(KEY.maintenance) === "true"}
                onCheckedChange={(on) => set(KEY.maintenance, String(on))}
              />
              <Input
                id="maintenance-end"
                type="datetime-local"
                label="Giờ kết thúc dự kiến"
                hint="Giờ Việt Nam. Để trống nếu chưa biết."
                value={endAt ? toVnLocal(endAt) : ""}
                onChange={(e) => {
                  const iso = vnLocalToIso(e.target.value);
                  set(KEY.maintenanceEnd, iso ?? "");
                }}
              />
              {PLATFORMS.map(({ id, label, store }) => (
                <fieldset key={id} className={styles.platform}>
                  <legend>{label}</legend>
                  <div className={styles.pair}>
                    <Input
                      id={`${id}-min`}
                      label="Bản tối thiểu"
                      value={valueOf(`app.${id}.min_version`)}
                      onChange={(e) => set(`app.${id}.min_version`, e.target.value)}
                    />
                    <Input
                      id={`${id}-latest`}
                      label="Bản mới nhất"
                      value={valueOf(`app.${id}.latest_version`)}
                      onChange={(e) => set(`app.${id}.latest_version`, e.target.value)}
                    />
                  </div>
                  <Input
                    id={`${id}-store`}
                    type="url"
                    label={`Đường dẫn ${store}`}
                    value={valueOf(`app.${id}.store_url`)}
                    onChange={(e) => set(`app.${id}.store_url`, e.target.value)}
                  />
                </fieldset>
              ))}
            </div>
          </Card>
        </TabPanel>

        <TabPanel value={DUE_DATA_TAB}>
          <DueDataPanel />
        </TabPanel>
      </Tabs>

      {step === "save" && (
        <ConfirmDialog
          open
          onOpenChange={(open) => !open && !save.isPending && setStep(null)}
          title={saveConfirm.title}
          description={
            <span className={styles.summary}>
              {summary.map((line) => (
                <span key={line.id}>{line.text}</span>
              ))}
              <span className={styles.muted}>{consequence}</span>
            </span>
          }
          cancelLabel={saveConfirm.cancel}
          confirmLabel={saveConfirm.confirm}
          loading={save.isPending}
          // Bật bảo trì phải xác nhận thêm MSG-A22-03
          onConfirm={() => (enablingMaintenance ? setStep("maintenance") : save.mutate())}
        />
      )}
      {step === "maintenance" && (
        <ConfirmDialog
          open
          destructive
          onOpenChange={(open) => !open && !save.isPending && setStep(null)}
          title={maintenanceConfirm.title}
          description={maintenanceConfirm.body}
          cancelLabel={maintenanceConfirm.cancel}
          confirmLabel={maintenanceConfirm.confirm}
          loading={save.isPending}
          onConfirm={() => save.mutate()}
        />
      )}
    </>
  );
}
