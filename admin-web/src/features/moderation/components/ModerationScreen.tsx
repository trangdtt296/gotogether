"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { DataTable, FilterGrid, FilterItem, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Card, Dropdown, EmptyState, Tabs } from "@/components/ui";
import { formatVnDateTime } from "@/features/legal/effective-time";
import { categoryLabel, moderationQueryKeys, STATUS } from "@/features/moderation/labels";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { ModerationDetail } from "./ModerationDetail";
import styles from "./moderation.module.css";

type Row = Schema<"ModerationItemRow">;
type Queue = "USER_REPORT" | "PHOTO_REMOVAL";

const FILTER_KEYS = ["queue", "status"] as const;
const DEFAULT_STATUS = "PENDING";

const STATUS_OPTIONS = [
  { value: DEFAULT_STATUS, label: "Chờ xử lý" },
  ...Object.entries(STATUS).map(([value, { label }]) => ({ value, label })),
  { value: "ALL", label: "Tất cả" },
];

/** ADM-15 Báo cáo vi phạm: hàng chờ bên trái, mục đang mở bên phải; vị trí giữ trên URL. */
export function ModerationScreen() {
  const router = useRouter();
  const pathname = usePathname();
  const search = useSearchParams();
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize } = list.params;
  const queue: Queue = filters.queue === "PHOTO_REMOVAL" ? "PHOTO_REMOVAL" : "USER_REPORT";
  const status = (filters.status ?? DEFAULT_STATUS) as "PENDING" | "ALL" | keyof typeof STATUS;
  const selectedId = Number(search.get("id")) || undefined;

  const items = useQuery({
    queryKey: [...moderationQueryKeys.lists, queue, status, page, pageSize],
    queryFn: () =>
      unwrap(
        api.GET("/admin/moderation/items", {
          params: { query: { queue, status, page, size: pageSize } },
        }),
      ),
    placeholderData: keepPreviousData,
    staleTime: 0,
  });
  const counts = useQuery({
    queryKey: moderationQueryKeys.counts,
    queryFn: () => unwrap(api.GET("/admin/moderation/pending-counts")),
    staleTime: 0,
    // Không đếm được thì chỉ ẩn số
    meta: { silentError: true },
  });

  const total = items.data?.totalItems ?? 0;
  // Hàng chờ trống thì không có gì để mở: bảng chiếm hết bề rộng, không hiện khung trống thứ hai
  const hasPanel = !!selectedId || total > 0;

  const select = (id: number) => {
    const next = new URLSearchParams(search);
    next.set("id", String(id));
    router.replace(`${pathname}?${next}`, { scroll: false });
  };

  const columns: Column<Row>[] = [
    {
      key: "category",
      header: "Danh mục, người gửi",
      cell: (r) => (
        <>
          {r.category === "SAFETY" ? (
            <Badge tone="danger">{categoryLabel(r.category)}</Badge>
          ) : (
            <strong>{categoryLabel(r.category)}</strong>
          )}
          <span className={styles.sub}>
            {formatVnDateTime(r.sentAt)} ·{" "}
            {r.reporterName ?? (r.category ? "Tài khoản đã xóa" : "Gửi từ trang web")}
          </span>
        </>
      ),
    },
    {
      key: "dueAt",
      header: "Hạn xử lý",
      width: 120,
      cell: (r) => {
        if (!r.dueAt) return "—";
        const [day, time] = formatVnDateTime(r.dueAt).split(" ");
        return (
          <>
            {day}
            <span className={r.overdue ? styles.overdue : styles.sub}>
              {r.overdue ? "Quá hạn" : time}
            </span>
          </>
        );
      },
    },
    {
      key: "status",
      header: "Trạng thái",
      width: 135,
      cell: (r) => (
        <>
          <Badge tone={STATUS[r.status].tone}>{STATUS[r.status].label}</Badge>
          {r.handlerName && <span className={styles.sub}>{r.handlerName}</span>}
        </>
      ),
    },
  ];

  return (
    <>
      <PageHeader
        title="Báo cáo vi phạm"
        description="Báo cáo người chơi gửi từ app. Sự cố an toàn luôn ở đầu, sau đó tới hạn gần nhất."
      />
      <Tabs
        label="Hàng chờ"
        // Tab "Ảnh nghi ngờ" ẩn ở MVP (QĐ-68)
        items={[
          { id: "USER_REPORT", label: "Báo cáo người dùng", count: counts.data?.userReports },
          { id: "PHOTO_REMOVAL", label: "Yêu cầu gỡ ảnh", count: counts.data?.photoRemovals },
        ]}
        value={queue}
        onValueChange={(v) => list.setFilters(v === "USER_REPORT" ? {} : { queue: v })}
      >
        <div className={styles.stack}>
          <FilterGrid>
            <FilterItem label="Trạng thái">
              <Dropdown
                aria-label="Trạng thái"
                options={STATUS_OPTIONS}
                value={status}
                onValueChange={(v) =>
                  list.setFilter("status", v === DEFAULT_STATUS ? undefined : v)
                }
              />
            </FilterItem>
          </FilterGrid>
          <div className={hasPanel ? styles.layout : styles.stack}>
            <DataTable
              label="Hàng chờ báo cáo"
              columns={columns}
              rows={items.data?.items}
              getRowId={(r) => String(r.id)}
              activeRowId={selectedId ? String(selectedId) : undefined}
              loading={items.isLoading}
              error={
                items.error
                  ? { message: errorMessageOf(items.error), onRetry: () => items.refetch() }
                  : undefined
              }
              empty={{
                title: "Không có mục nào đang chờ",
                description:
                  queue === "USER_REPORT"
                    ? "Báo cáo người chơi gửi từ app sẽ hiện ở đây."
                    : "Mở một báo cáo rồi chọn “Chuyển sang Yêu cầu gỡ ảnh” để đưa vào đây.",
              }}
              activeFilters={
                filters.status
                  ? [`Trạng thái: ${STATUS_OPTIONS.find((o) => o.value === status)?.label}`]
                  : []
              }
              onClearFilters={() => list.setFilter("status", undefined)}
              onRowClick={(r) => select(r.id)}
            />
            {total > 0 && (
              <Pagination
                page={page}
                pageSize={pageSize}
                total={total}
                onPageChange={list.setPage}
                onPageSizeChange={list.setPageSize}
              />
            )}
            {hasPanel &&
              (selectedId ? (
                <div className={styles.detail}>
                  <ModerationDetail
                    key={selectedId}
                    id={selectedId}
                    onMoved={() =>
                      router.replace(`${pathname}?queue=PHOTO_REMOVAL&id=${selectedId}`, {
                        scroll: false,
                      })
                    }
                  />
                </div>
              ) : (
                <Card className={styles.placeholder}>
                  <EmptyState
                    icon="warning"
                    title="Chưa mở mục nào"
                    description="Chọn một mục trong danh sách để xem và xử lý."
                  />
                </Card>
              ))}
          </div>
        </div>
      </Tabs>
    </>
  );
}
