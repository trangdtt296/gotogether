"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useRouter } from "next/navigation";
import { useState } from "react";
import {
  DataTable,
  FilterPanel,
  Pagination,
  useClientTable,
  type Column,
  type RowAction,
} from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Banner, Button, ConfirmDialog, toast, type Tone } from "@/components/ui";
import { auditLogHref } from "@/features/audit/link";
import { formatDate, suggestedStartDate } from "@/features/seasons/dates";
import { finalizeConfirm } from "@/features/seasons/messages";
import { seasonQueryKeys, type Season } from "@/features/seasons/types";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { formatDateTime } from "@/lib/format";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { SeasonFormDrawer, type SeasonFormMode } from "./SeasonFormDrawer";
import styles from "./seasons.module.css";

const STATUS: Record<Season["status"], { label: string; tone: Tone }> = {
  UPCOMING: { label: "Sắp tới", tone: "info" },
  RUNNING: { label: "Đang chạy", tone: "success" },
  PENDING_FINALIZE: { label: "Chờ chốt", tone: "warning" },
  FINALIZED: { label: "Đã chốt", tone: "neutral" },
};

type Command = { kind: "finalize" | "poster" | "delete"; season: Season };

const run = async ({ kind, season }: Command) => {
  const params = { path: { id: season.id } };
  if (kind === "finalize") await unwrap(api.POST("/admin/seasons/{id}/finalize", { params }));
  else if (kind === "poster") await unwrap(api.POST("/admin/seasons/{id}/open-poster", { params }));
  else await unwrap(api.DELETE("/admin/seasons/{id}", { params }));
};

const DONE: Record<Command["kind"], (name: string) => string> = {
  finalize: (name) => `Đã chốt bảng xếp hạng ${name}.`,
  poster: (name) => `Đã mở poster cuối mùa ${name}.`,
  delete: (name) => `Đã xóa ${name}.`,
};

/** ADM-19 Mùa chơi: danh sách mùa, tạo mùa, chốt bảng xếp hạng, mở poster cuối mùa. */
export function SeasonScreen() {
  const queryClient = useQueryClient();
  const canSeeLog = useCan("ADM-25");
  const router = useRouter();
  const [form, setForm] = useState<SeasonFormMode | null>(null);
  const [confirming, setConfirming] = useState<Command | null>(null);

  const list = useQuery({
    queryKey: seasonQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/seasons")),
  });
  const seasons = list.data;
  const defaults = useQuery({
    queryKey: seasonQueryKeys.defaults,
    queryFn: () => unwrap(api.GET("/admin/seasons/defaults")),
  });
  const refresh = () => void queryClient.invalidateQueries({ queryKey: seasonQueryKeys.list });

  const command = useMutation({
    mutationFn: run,
    onSuccess: (_, c) => toast({ tone: "success", title: DONE[c.kind](c.season.name) }),
    onError: (error) => {
      // Mất mạng, 5xx, hết phiên đã báo chung
      if (error instanceof ApiError && error.status < 500 && ![401, 403].includes(error.status)) {
        toast({ tone: "danger", title: error.displayMessage ?? "Không thực hiện được." });
      }
    },
    onSettled: () => {
      setConfirming(null);
      refresh();
    },
  });

  const rowActions = (s: Season): RowAction[] => {
    const actions: RowAction[] = [];
    if (s.status === "UPCOMING" || s.status === "RUNNING") {
      actions.push({
        key: "edit",
        label: "Sửa",
        icon: "edit",
        onSelect: () => setForm({ kind: "edit", season: s }),
      });
    }
    if (canSeeLog) {
      actions.push({
        key: "log",
        label: "Xem nhật ký",
        icon: "clock",
        onSelect: () => router.push(auditLogHref("SEASON", s.id)),
      });
    }
    if (s.deletable) {
      actions.push({
        key: "delete",
        label: "Xóa",
        icon: "trash",
        tone: "danger",
        onSelect: () => setConfirming({ kind: "delete", season: s }),
      });
    }
    return actions;
  };

  const columns: Column<Season>[] = [
    { key: "name", header: "Tên mùa", sortValue: (s) => s.name, cell: (s) => s.name },
    {
      key: "start",
      header: "Bắt đầu",
      width: 140,
      sortValue: (s) => s.startDate,
      cell: (s) => formatDate(s.startDate),
    },
    {
      key: "end",
      header: "Kết thúc",
      width: 140,
      sortValue: (s) => s.endDate,
      cell: (s) => formatDate(s.endDate),
    },
    {
      key: "weeks",
      header: "Số tuần",
      numeric: true,
      width: 110,
      sortValue: (s) => s.weeks,
      cell: (s) => s.weeks,
    },
    {
      key: "status",
      header: "Trạng thái",
      width: 150,
      cell: (s) => <Badge tone={STATUS[s.status].tone}>{STATUS[s.status].label}</Badge>,
    },
    {
      key: "ranking",
      header: "Cuối mùa",
      width: 320,
      cell: (s) => (
        <div className={styles.actions}>
          {s.status === "PENDING_FINALIZE" && (
            <Button onClick={() => setConfirming({ kind: "finalize", season: s })}>
              Chốt bảng xếp hạng
            </Button>
          )}
          {s.status === "FINALIZED" && !s.posterOpenedAt && (
            <Button
              variant="secondary"
              loading={command.isPending && command.variables?.season.id === s.id}
              onClick={() => command.mutate({ kind: "poster", season: s })}
            >
              Mở poster cuối mùa
            </Button>
          )}
          {s.posterOpenedAt && (
            <span className={styles.muted}>Đã mở poster {formatDateTime(s.posterOpenedAt)}</span>
          )}
        </div>
      ),
    },
  ];

  // Mỗi năm khoảng 4 mùa, API trả đủ một lần nên lọc, phân trang ngay trên trình duyệt
  const view = useClientTable(seasons, {
    columns,
    searchText: (s) => s.name,
    filters: [
      {
        key: "status",
        label: "Trạng thái",
        options: Object.entries(STATUS).map(([value, { label }]) => ({ value, label })),
        match: (s, v) => s.status === v,
      },
    ],
  });

  const loadError =
    list.error &&
    (list.error instanceof ApiError && list.error.displayMessage
      ? list.error.displayMessage
      : requireMsg(COMMON_MSG.serverBusy).body);

  // Danh sách xếp mới nhất trước
  const lastEnd = seasons?.[0]?.endDate;
  const createButton = (
    <Button
      icon="plus"
      disabled={list.isPending || !defaults.data}
      onClick={() =>
        setForm({ kind: "create", startDate: lastEnd ? suggestedStartDate(lastEnd) : "" })
      }
    >
      Tạo mùa
    </Button>
  );

  const pending = seasons?.filter((s) => s.status === "PENDING_FINALIZE") ?? [];
  const finalize = confirming?.kind === "finalize" ? finalizeConfirm(confirming.season.name) : null;

  return (
    <>
      <PageHeader
        title="Mùa chơi"
        description="Mùa gồm các tuần liên tiếp, giữa 2 mùa có 1 tuần để chốt bảng xếp hạng."
        actions={createButton}
      />
      <div className={styles.content}>
        {pending.map((s) => (
          <Banner key={s.id} tone="warning">
            {s.name} đã kết thúc lúc 23:59:59 Chủ nhật {formatDate(s.endDate)}. Chốt bảng xếp hạng
            trong tối đa 1 ngày.
          </Banner>
        ))}
        <FilterPanel
          {...view.filterPanel}
          search={{ key: "q", label: "Tìm kiếm", placeholder: "Tìm tên mùa" }}
        />
        <DataTable
          {...view.table}
          label="Mùa chơi"
          columns={columns}
          getRowId={(s) => String(s.id)}
          loading={list.isPending}
          error={loadError ? { message: loadError, onRetry: () => list.refetch() } : undefined}
          empty={{
            title: "Chưa có mùa nào",
            description: "Tạo mùa đầu tiên, bắt đầu vào một ngày Thứ Hai.",
            action: createButton,
          }}
          rowActions={rowActions}
        />
        <Pagination {...view.pagination} />
      </div>

      {form && defaults.data && (
        <SeasonFormDrawer
          mode={form}
          defaults={defaults.data}
          onClose={() => setForm(null)}
          onSaved={() => {
            setForm(null);
            refresh();
          }}
        />
      )}

      {confirming && (
        <ConfirmDialog
          open
          destructive={confirming.kind === "delete"}
          onOpenChange={(open) => !open && !command.isPending && setConfirming(null)}
          title={finalize?.title ?? `Xóa ${confirming.season.name}?`}
          description={
            finalize?.body ?? `Mùa và ${confirming.season.weeks} tuần của mùa sẽ bị xóa.`
          }
          cancelLabel={finalize?.cancel}
          confirmLabel={finalize?.confirm ?? "Xóa"}
          loading={command.isPending}
          onConfirm={() => command.mutate(confirming)}
        />
      )}
    </>
  );
}
