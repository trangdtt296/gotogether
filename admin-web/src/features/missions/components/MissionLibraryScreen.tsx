"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { DataTable, FilterPanel, Pagination, type Column, type RowAction } from "@/components/data";
import { PageHeader } from "@/components/layout";
import {
  Badge,
  Button,
  ConfirmDialog,
  DifficultyBadge,
  toast,
  type Difficulty,
} from "@/components/ui";
import { auditLogHref } from "@/features/audit/link";
import { cityQueryKeys } from "@/features/cities/types";
import { archiveConfirm, MISSION_MSG } from "@/features/missions/messages";
import {
  DIFFICULTY_LABEL,
  missionQueryKeys,
  SOURCE_LABEL,
  STATUS,
  TYPE_LABEL,
  type Mission,
} from "@/features/missions/types";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { formatNumber } from "@/lib/format";
import { ApiError, errorMessageOf, NetworkError } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { requireMsg } from "@/lib/messages";
import { CloneMissionDialog } from "./CloneMissionDialog";
import styles from "./missions.module.css";

const FILTER_KEYS = ["q", "cityId", "type", "difficulty", "source", "status"] as const;

const FILTER_LABELS: Record<(typeof FILTER_KEYS)[number], string> = {
  q: "Từ khóa",
  cityId: "Thành phố",
  type: "Loại",
  difficulty: "Độ khó",
  source: "Nguồn",
  status: "Trạng thái",
};

const toOptions = (labels: Record<string, string>) =>
  Object.entries(labels).map(([value, label]) => ({ value, label }));

// BR-05, QĐ-65: không có loại "Bí mật"
const TYPE_OPTIONS = toOptions(TYPE_LABEL).filter((o) => o.value !== "SECRET");
const STATUS_OPTIONS = Object.entries(STATUS).map(([value, { label }]) => ({ value, label }));

/** MSG-A03-03 / MSG-A03-04 (E2). */
const loadMessage = (error: unknown) => {
  if (error instanceof NetworkError) return requireMsg(MISSION_MSG.offline).body;
  if (error instanceof ApiError && error.status >= 500) {
    return requireMsg(MISSION_MSG.serverBusy).body;
  }
  return errorMessageOf(error);
};

/** ADM-03 Kho nhiệm vụ: bảng, lọc / tìm trên URL, nhân bản, lưu trữ. */
export function MissionLibraryScreen() {
  const router = useRouter();
  const queryClient = useQueryClient();
  const canSeeLog = useCan("ADM-25");
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize, sort } = list.params;
  const [cloning, setCloning] = useState<Mission | null>(null);
  const [archiving, setArchiving] = useState<Mission | null>(null);

  const query = {
    q: filters.q,
    cityId: filters.cityId ? Number(filters.cityId) : undefined,
    type: filters.type as "SINGLE_POINT" | "CITY_FREE" | undefined,
    difficulty: filters.difficulty as Mission["difficulty"] | undefined,
    source: filters.source as Mission["source"] | undefined,
    status: filters.status as Mission["status"] | undefined,
  };
  const missions = useQuery({
    queryKey: [...missionQueryKeys.all, query, sort, page, pageSize],
    queryFn: () =>
      unwrap(
        api.GET("/admin/missions", { params: { query: { ...query, sort, page, size: pageSize } } }),
      ),
    placeholderData: keepPreviousData,
  });
  // Vai trò Nội dung xem được danh mục thành phố (ADM-18:VIEW)
  const cities = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });
  const cityOptions = (cities.data ?? []).map((c) => ({ value: String(c.id), label: c.name }));
  const refresh = () => void queryClient.invalidateQueries({ queryKey: missionQueryKeys.all });

  const archive = useMutation({
    mutationFn: (m: Mission) =>
      unwrap(api.POST("/admin/missions/{id}/archive", { params: { path: { id: m.id } } })),
    onSuccess: (_, m) => toast({ tone: "success", title: `Đã lưu trữ ${m.code}.` }),
    onError: (error) => {
      // MSG-A03-02 (V-01, E1); mất mạng, 5xx, hết phiên đã báo chung
      if (error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status)) {
        toast({ tone: "danger", title: error.displayMessage ?? "Không lưu trữ được." });
      }
    },
    onSettled: () => {
      setArchiving(null);
      refresh();
    },
  });

  const open = (m: Mission) => router.push(`/missions/${m.id}`); // AC-01

  const rowActions = (m: Mission): RowAction[] => {
    const actions: RowAction[] = [
      { key: "edit", label: "Sửa", icon: "edit", onSelect: () => open(m) },
      { key: "clone", label: "Nhân bản", icon: "copy", onSelect: () => setCloning(m) },
    ];
    // AC-03: nhiệm vụ đã lên lịch vẫn bấm được để thấy MSG-A03-02 (E1)
    if (m.status !== "ARCHIVED") {
      actions.push({
        key: "archive",
        label: "Lưu trữ",
        icon: "trash",
        onSelect: () => setArchiving(m),
      });
    }
    if (canSeeLog) {
      actions.push({
        key: "log",
        label: "Xem nhật ký",
        icon: "clock",
        onSelect: () => router.push(auditLogHref("MISSION", m.id)),
      });
    }
    return actions;
  };

  // Phân trang ở API nên sắp xếp cũng ở API; `sortValue` bật nút sắp xếp trên tiêu đề cột
  const columns: Column<Mission>[] = [
    {
      key: "code",
      sortValue: (m) => m.code,
      header: "Mã",
      mono: true,
      width: 110,
      cell: (m) => m.code,
    },
    {
      key: "title",
      sortValue: (m) => m.title,
      header: "Nhiệm vụ / Địa điểm",
      // Tên địa điểm (ADM-04 ô 10) là dòng phụ dưới tên; nhiệm vụ Tự do không có
      cell: (m) => (
        <>
          <span className={styles.title} title={m.title}>
            {m.title}
          </span>
          {m.address && (
            <span className={styles.subtitle} title={m.address}>
              {m.address}
            </span>
          )}
        </>
      ),
    },
    {
      key: "city",
      sortValue: (m) => m.cityName,
      header: "Thành phố",
      width: 120,
      cell: (m) => m.cityName,
    },
    {
      key: "type",
      sortValue: (m) => m.type,
      header: "Loại",
      width: 190,
      cell: (m) => TYPE_LABEL[m.type],
    },
    {
      key: "difficulty",
      sortValue: (m) => m.difficulty,
      header: "Độ khó",
      width: 115,
      cell: (m) => (
        <DifficultyBadge
          difficulty={m.difficulty.toLowerCase() as Difficulty}
          points={`+${m.points}`}
        />
      ),
    },
    {
      key: "source",
      sortValue: (m) => m.source,
      header: "Nguồn",
      width: 130,
      // BR-04: tên người đề xuất chỉ có khi họ bật "Hiện tên tôi"
      cell: (m) => (m.proposerName ? `Đề xuất của ${m.proposerName}` : SOURCE_LABEL[m.source]),
    },
    {
      key: "status",
      sortValue: (m) => m.status,
      header: "Trạng thái",
      width: 150,
      cell: (m) => <Badge tone={STATUS[m.status].tone}>{STATUS[m.status].label}</Badge>,
    },
    {
      key: "releaseCount",
      sortValue: (m) => m.releaseCount,
      header: "Lần phát hành",
      numeric: true,
      width: 130,
      cell: (m) => formatNumber(m.releaseCount),
    },
  ];

  const createButton = (
    <Button icon="plus" onClick={() => router.push("/missions/new")}>
      Tạo nhiệm vụ
    </Button>
  );
  const confirm = archiveConfirm();

  return (
    <>
      <PageHeader
        title="Kho nhiệm vụ"
        description="Mỗi nhiệm vụ thuộc một thành phố. Chỉ nhiệm vụ Sẵn sàng mới xếp được vào lịch tuần."
        actions={createButton}
      />
      <div className={styles.stack}>
        <FilterPanel
          search={{ key: "q", label: "Tìm kiếm", placeholder: "Tìm theo tên, mã hoặc địa điểm" }}
          values={filters as Record<string, string>}
          onApply={(next) => list.setFilters(next)}
          fields={[
            { key: "cityId", label: FILTER_LABELS.cityId, options: cityOptions },
            { key: "status", label: FILTER_LABELS.status, options: STATUS_OPTIONS },
            { key: "type", label: FILTER_LABELS.type, options: TYPE_OPTIONS },
            {
              key: "difficulty",
              label: FILTER_LABELS.difficulty,
              options: toOptions(DIFFICULTY_LABEL),
            },
            { key: "source", label: FILTER_LABELS.source, options: toOptions(SOURCE_LABEL) },
          ]}
        />
        <DataTable
          label="Kho nhiệm vụ"
          columns={columns}
          rows={missions.data?.items}
          getRowId={(m) => String(m.id)}
          loading={missions.isLoading}
          error={
            missions.error
              ? { message: loadMessage(missions.error), onRetry: () => missions.refetch() }
              : undefined
          }
          empty={{
            title: "Chưa có nhiệm vụ nào",
            description: "Tạo nhiệm vụ đầu tiên.",
            action: createButton,
          }}
          activeFilters={list.activeFilterLabels(FILTER_LABELS, (name, value) => {
            const options =
              name === "cityId"
                ? cityOptions
                : [
                    ...TYPE_OPTIONS,
                    ...STATUS_OPTIONS,
                    ...toOptions(DIFFICULTY_LABEL),
                    ...toOptions(SOURCE_LABEL),
                  ];
            return options.find((o) => o.value === value)?.label ?? value;
          })}
          onClearFilters={list.clearFilters}
          sort={list.sortState}
          onSortChange={list.setSortState}
          onRowClick={open}
          rowActions={rowActions}
        />
        <Pagination
          page={page}
          pageSize={pageSize}
          total={missions.data?.totalItems ?? 0}
          onPageChange={list.setPage}
          onPageSizeChange={list.setPageSize}
        />
      </div>

      {cloning && (
        <CloneMissionDialog
          mission={cloning}
          cities={cities.data ?? []}
          onClose={() => setCloning(null)}
          onCloned={() => {
            setCloning(null);
            refresh();
          }}
        />
      )}

      {archiving && (
        <ConfirmDialog
          open
          onOpenChange={(o) => !o && !archive.isPending && setArchiving(null)}
          title={confirm.title}
          description={confirm.body}
          cancelLabel={confirm.cancel}
          confirmLabel={confirm.confirm}
          loading={archive.isPending}
          onConfirm={() => archive.mutate(archiving)}
        />
      )}
    </>
  );
}
