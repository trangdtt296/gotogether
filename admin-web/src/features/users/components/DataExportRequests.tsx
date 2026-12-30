"use client";

import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { DataTable, FilterGrid, FilterItem, Pagination, type Column } from "@/components/data";
import { Badge, Button, Dialog, Dropdown, toast } from "@/components/ui";
import { formatVnDate, formatVnDateTime } from "@/lib/effective-time";
import { dataExportQueryKeys } from "@/features/users/labels";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { useUrlPaging, useUrlState } from "@/lib/list/use-url-state";
import { errorMessageOf } from "@/lib/http";
import { fillMsgParams, msgButtons, requireMsg } from "@/lib/messages";
import { ActionError } from "./ActionError";
import styles from "./users.module.css";

type Row = Schema<"DataExportRow">;

const STATUS = {
  PENDING: { label: "Chờ gửi", tone: "warning" },
  SENT: { label: "Đã gửi link", tone: "success" },
  EXPIRED: { label: "Link hết hạn", tone: "neutral" },
} as const;

const OPTIONS = [
  { value: "PENDING", label: "Chờ gửi" },
  { value: "ALL", label: "Tất cả" },
];

/** ADM-16 luồng chính 4: yêu cầu bản sao dữ liệu gửi từ ADM-24. */
export function DataExportRequests({ onOpenUser }: { onOpenUser: (id: number) => void }) {
  const [search, setUrl] = useUrlState();
  const { page, pageSize: size, setPage, setPageSize } = useUrlPaging();
  const filter = search.get("status") === "ALL" ? "ALL" : "PENDING";
  const [sending, setSending] = useState<Row>();
  const pendingOnly = filter === "PENDING";

  const requests = useQuery({
    queryKey: [...dataExportQueryKeys.all, pendingOnly, page, size],
    queryFn: () =>
      unwrap(
        api.GET("/admin/data-export-requests", { params: { query: { pendingOnly, page, size } } }),
      ),
    placeholderData: keepPreviousData,
    staleTime: 0,
  });

  const columns: Column<Row>[] = [
    {
      key: "user",
      header: "Người yêu cầu",
      cell: (r) => (
        <>
          <strong>{r.displayName ?? "Chưa đặt tên"}</strong>
          <span className={styles.sub}>
            {r.username ? `@${r.username} · ` : ""}
            {r.userCode}
          </span>
        </>
      ),
    },
    { key: "email", header: "Email nhận link", cell: (r) => r.email ?? "—" },
    {
      key: "requestedAt",
      header: "Yêu cầu lúc",
      width: 150,
      cell: (r) => formatVnDateTime(r.requestedAt),
    },
    {
      key: "dueAt",
      header: "Hạn xử lý",
      width: 120,
      cell: (r) => (
        <>
          {formatVnDate(r.dueAt)}
          {r.overdue && <span className={styles.overdue}>Quá hạn</span>}
        </>
      ),
    },
    {
      key: "status",
      header: "Trạng thái",
      width: 190,
      cell: (r) => (
        <>
          <Badge tone={STATUS[r.status].tone}>{STATUS[r.status].label}</Badge>
          {r.sentAt && (
            <span className={styles.sub}>
              {formatVnDateTime(r.sentAt)}
              {r.senderName ? ` · ${r.senderName}` : ""}
            </span>
          )}
        </>
      ),
    },
    {
      key: "action",
      header: "Thao tác",
      width: 170,
      cell: (r) =>
        r.status === "PENDING" ? (
          <Button
            size="sm"
            onClick={(e) => {
              e.stopPropagation();
              setSending(r);
            }}
            // Enter trên nút không mở hồ sơ của dòng
            onKeyDown={(e) => e.stopPropagation()}
          >
            Tạo tệp và gửi
          </Button>
        ) : null,
    },
  ];

  return (
    <div className={styles.stack}>
      <p className={styles.hint}>
        Người chơi xin bản sao dữ liệu cá nhân của họ từ trang web. Bấm “Tạo tệp và gửi” để gửi link
        tải tới email của tài khoản trước hạn xử lý.
      </p>
      <FilterGrid>
        <FilterItem label="Trạng thái">
          <Dropdown
            aria-label="Trạng thái"
            options={OPTIONS}
            value={filter}
            onValueChange={(v) =>
              setUrl({ status: v === "PENDING" ? undefined : v, page: undefined })
            }
          />
        </FilterItem>
      </FilterGrid>
      <DataTable
        label="Yêu cầu bản sao dữ liệu"
        columns={columns}
        rows={requests.data?.items}
        getRowId={(r) => String(r.id)}
        loading={requests.isLoading}
        refreshing={requests.isPlaceholderData}
        error={
          requests.error
            ? { message: errorMessageOf(requests.error), onRetry: () => requests.refetch() }
            : undefined
        }
        empty={{
          title: pendingOnly ? "Không có yêu cầu nào đang chờ" : "Chưa có yêu cầu nào",
          description: "Yêu cầu người dùng gửi từ trang web sẽ hiện ở đây.",
        }}
        onRowClick={(r) => onOpenUser(r.userId)}
      />
      <Pagination
        page={page}
        pageSize={size}
        total={requests.data?.totalItems ?? 0}
        onPageChange={setPage}
        onPageSizeChange={setPageSize}
      />
      {sending && <SendDialog request={sending} onClose={() => setSending(undefined)} />}
    </div>
  );
}

/** AC-04, MSG-A16-06. Không gửi được email (MSG-A16-07) thì báo bằng toast chung. */
function SendDialog({ request, onClose }: { request: Row; onClose: () => void }) {
  const queryClient = useQueryClient();
  const msg = requireMsg("MSG-A16-06");
  const [cancel, confirm] = msgButtons(msg);
  const send = useMutation({
    mutationFn: () =>
      unwrap(
        api.POST("/admin/data-export-requests/{requestId}/send", {
          params: { path: { requestId: request.id } },
        }),
      ),
    onSuccess: () => {
      toast({ tone: "success", title: requireMsg("MSG-A16-08").body });
      onClose();
    },
    // Lỗi 409: người khác vừa gửi, danh sách cũng cần tải lại
    onSettled: () => queryClient.invalidateQueries({ queryKey: dataExportQueryKeys.all }),
  });

  return (
    <Dialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={fillMsgParams(msg.title, {
        "tên đăng nhập": request.username ?? request.displayName ?? request.userCode,
      })}
      description={msg.body}
      actions={
        <>
          <Button variant="secondary" onClick={onClose} disabled={send.isPending}>
            {cancel}
          </Button>
          <Button onClick={() => send.mutate()} loading={send.isPending}>
            {confirm}
          </Button>
        </>
      }
    >
      <div className={styles.stack}>
        <span>
          Email nhận link: <strong>{request.email}</strong>
        </span>
        <ActionError error={send.error} />
      </div>
    </Dialog>
  );
}
