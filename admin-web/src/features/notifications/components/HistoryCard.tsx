"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { DataTable, Pagination, type Column } from "@/components/data";
import { Badge, Card } from "@/components/ui";
import { formatVnDateTime } from "@/lib/effective-time";
import {
  audienceLabel,
  CATEGORIES,
  count,
  historyKey,
  labelOf,
  type ManualPushRow,
} from "@/features/notifications/types";
import { api, unwrap } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import styles from "./notifications.module.css";

const columns: Column<ManualPushRow>[] = [
  {
    key: "sentAt",
    header: "Thời điểm, người gửi",
    width: 190,
    cell: (r) => (
      <>
        {formatVnDateTime(r.sentAt)}
        <span className={styles.sub}>{r.senderName}</span>
      </>
    ),
  },
  {
    key: "content",
    header: "Thông báo",
    cell: (r) => (
      <>
        <strong>{r.title}</strong>
        <span className={styles.sub}>{r.body}</span>
      </>
    ),
  },
  {
    key: "audience",
    header: "Đối tượng, loại",
    width: 210,
    cell: (r) => (
      <>
        {audienceLabel(r)}
        <span className={styles.sub}>{labelOf(CATEGORIES, r.category)}</span>
      </>
    ),
  },
  {
    key: "recipients",
    header: "Người nhận",
    numeric: true,
    width: 150,
    cell: (r) => (
      <>
        {count(r.recipientCount)}
        <span className={styles.sub}>
          {r.status === "SENDING" ? (
            <Badge tone="info">Đang gửi</Badge>
          ) : (
            `${count(r.pushedCount)} nhận đẩy`
          )}
        </span>
        {r.status === "FAILED" && <Badge tone="warning">Gửi đẩy dở</Badge>}
      </>
    ),
  },
  {
    key: "opened",
    header: "Đã mở",
    numeric: true,
    width: 110,
    cell: (r) => (
      <>
        {count(r.openedCount)}
        {r.recipientCount > 0 && (
          <span className={styles.sub}>
            {Math.round((r.openedCount / r.recipientCount) * 100)}%
          </span>
        )}
      </>
    ),
  },
];

/** STT 3, luồng chính 4. */
export function HistoryCard() {
  const list = useListParams([] as const);
  const { page, pageSize } = list.params;
  const history = useQuery({
    queryKey: [...historyKey, page, pageSize],
    queryFn: () =>
      unwrap(api.GET("/admin/notifications", { params: { query: { page, size: pageSize } } })),
    placeholderData: keepPreviousData,
    staleTime: 0,
    // Gửi đẩy chạy nền ở máy chủ
    refetchInterval: (q) =>
      q.state.data?.items.some((r) => r.status === "SENDING") ? 3000 : false,
  });

  return (
    <Card title="Lịch sử gửi">
      <DataTable
        label="Lịch sử gửi"
        columns={columns}
        rows={history.data?.items}
        getRowId={(r) => String(r.id)}
        loading={history.isLoading}
        refreshing={history.isPlaceholderData}
        error={
          history.error
            ? { message: errorMessageOf(history.error), onRetry: () => history.refetch() }
            : undefined
        }
        empty={{
          title: "Chưa gửi thông báo nào",
          description: "Thông báo đã gửi sẽ hiện ở đây, kèm số người nhận và số người mở.",
        }}
      />
      <Pagination
        page={page}
        pageSize={pageSize}
        total={history.data?.totalItems ?? 0}
        onPageChange={list.setPage}
        onPageSizeChange={list.setPageSize}
      />
    </Card>
  );
}
