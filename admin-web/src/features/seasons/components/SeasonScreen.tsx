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
import { Badge, Button, ConfirmDialog, Drawer, toast } from "@/components/ui";
import { auditLogHref } from "@/features/audit/link";
import { cityQueryKeys } from "@/features/cities/types";
import { formatDate, today } from "@/features/seasons/dates";
import { cancelConfirm, publishConfirm, seasonToast } from "@/features/seasons/messages";
import { seasonQueryKeys, STATUS, statusOf, type Season } from "@/features/seasons/types";
import { api, unwrap } from "@/lib/api/client";
import { useCan } from "@/lib/auth/session-context";
import { ApiError } from "@/lib/http";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { SeasonFormDrawer, type SeasonFormMode } from "./SeasonFormDrawer";
import styles from "./seasons.module.css";

type Command = { kind: "publish" | "cancel"; season: Season };

const run = async ({ kind, season }: Command) => {
  const params = { path: { id: season.id } };
  if (kind === "publish") await unwrap(api.POST("/admin/seasons/{id}/publish", { params }));
  else await unwrap(api.POST("/admin/seasons/{id}/cancel", { params }));
};

const DONE = {
  publish: "published",
  cancel: "cancelled",
} as const;

/** Nhiều thành phố có thể đặt tên mùa giống nhau nên luôn kèm tên thành phố. */
const seasonLabel = (s: Season) => `${s.name} (${s.cityName})`;

/** Chữ hộp xác nhận (MSG-A19-02 tới 04, 09, 10). */
function confirmTexts({ kind, season }: Command) {
  const name = seasonLabel(season);
  if (kind === "publish") {
    const late = season.startDate < today();
    return publishConfirm(name, late ? formatDate(season.startDate) : null);
  }
  return cancelConfirm(name, season.scheduledCount, season.status === "DRAFT");
}

const editable = (s: Season) => ["DRAFT", "UPCOMING", "RUNNING"].includes(s.status);

/** Chi tiết chỉ xem của mùa không sửa được nữa (bấm vào dòng). */
function SeasonDetailDrawer({ season, onClose }: { season: Season; onClose: () => void }) {
  const rows: [string, React.ReactNode][] = [
    [
      "Trạng thái",
      <Badge key="status" tone={statusOf(season.status).tone}>
        {statusOf(season.status).label}
      </Badge>,
    ],
    ["Thành phố", season.cityName],
    ["Ngày bắt đầu", formatDate(season.startDate)],
    ["Ngày kết thúc", formatDate(season.endDate)],
    ["Số tuần", `${season.weeks} tuần`],
  ];
  return (
    <Drawer
      open
      onOpenChange={(open) => !open && onClose()}
      title={season.name}
      footer={
        <Button variant="secondary" onClick={onClose}>
          Đóng
        </Button>
      }
    >
      <dl className={styles.detail}>
        {rows.map(([term, value]) => (
          <div key={term}>
            <dt>{term}</dt>
            <dd>{value}</dd>
          </div>
        ))}
      </dl>
    </Drawer>
  );
}

/** ADM-19 Mùa chơi: danh sách mùa, tạo, công bố, sửa, hủy. Hết mùa hệ thống tự chốt bảng. */
export function SeasonScreen() {
  const queryClient = useQueryClient();
  const canSeeLog = useCan("ADM-25");
  const router = useRouter();
  const [form, setForm] = useState<SeasonFormMode | null>(null);
  const [confirming, setConfirming] = useState<Command | null>(null);
  const [viewingId, setViewingId] = useState<number | null>(null);

  const list = useQuery({
    queryKey: seasonQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/seasons")),
  });
  const seasons = list.data;
  const defaults = useQuery({
    queryKey: seasonQueryKeys.defaults,
    queryFn: () => unwrap(api.GET("/admin/seasons/defaults")),
  });
  const cities = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });
  const viewing = seasons?.find((s) => s.id === viewingId);
  const refresh = () => void queryClient.invalidateQueries({ queryKey: seasonQueryKeys.list });

  const command = useMutation({
    mutationFn: run,
    onSuccess: (_, c) =>
      toast({ tone: "success", title: seasonToast(DONE[c.kind], seasonLabel(c.season)) }),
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
    if (s.status === "DRAFT") {
      actions.push({
        key: "publish",
        label: "Công bố",
        icon: "check",
        onSelect: () => setConfirming({ kind: "publish", season: s }),
      });
    }
    if (editable(s)) {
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
    if (s.status === "DRAFT" || s.status === "UPCOMING") {
      actions.push({
        key: "cancel",
        label: "Hủy mùa",
        icon: "trash",
        tone: "danger",
        onSelect: () => setConfirming({ kind: "cancel", season: s }),
      });
    }
    return actions;
  };

  const columns: Column<Season>[] = [
    {
      key: "city",
      header: "Thành phố",
      width: 180,
      sortValue: (s) => s.cityName,
      cell: (s) => s.cityName,
    },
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
      cell: (s) => <Badge tone={statusOf(s.status).tone}>{statusOf(s.status).label}</Badge>,
    },
  ];

  // Mỗi thành phố khoảng 4 mùa một năm, API trả đủ một lần nên lọc, phân trang ngay trên trình duyệt
  const view = useClientTable(seasons, {
    columns,
    searchText: (s) => s.name,
    filters: [
      {
        key: "city",
        label: "Thành phố",
        options: (cities.data ?? []).map((c) => ({ value: String(c.id), label: c.name })),
        match: (s, v) => String(s.cityId) === v,
      },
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

  const createButton = (
    <Button
      icon="plus"
      disabled={list.isPending || !defaults.data || !cities.data}
      onClick={() => setForm({ kind: "create" })}
    >
      Tạo mùa
    </Button>
  );

  const dialog = confirming && confirmTexts(confirming);

  return (
    <>
      <PageHeader
        title="Mùa chơi"
        description="Mỗi thành phố có mùa riêng, gồm các tuần liên tiếp. Các mùa của cùng một thành phố không được trùng thời gian."
        actions={createButton}
      />
      <div className={styles.content}>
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
            description: "Tạo mùa đầu tiên.",
            action: createButton,
          }}
          rowActions={rowActions}
          // Mùa còn sửa được thì vào thẳng biểu mẫu sửa, còn lại mở bảng chỉ xem
          onRowClick={(s) => {
            if (!editable(s)) setViewingId(s.id);
            else if (defaults.data) setForm({ kind: "edit", season: s });
          }}
          activeRowId={
            viewing
              ? String(viewing.id)
              : form?.kind === "edit"
                ? String(form.season.id)
                : undefined
          }
        />
        <Pagination {...view.pagination} />
      </div>

      {viewing && <SeasonDetailDrawer season={viewing} onClose={() => setViewingId(null)} />}

      {form && defaults.data && (
        <SeasonFormDrawer
          mode={form}
          defaults={defaults.data}
          cities={cities.data ?? []}
          seasons={seasons ?? []}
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
          destructive={confirming.kind === "cancel"}
          onOpenChange={(open) => !open && !command.isPending && setConfirming(null)}
          title={dialog!.title}
          description={dialog!.body}
          cancelLabel={dialog!.cancel}
          confirmLabel={dialog!.confirm}
          loading={command.isPending}
          onConfirm={() => command.mutate(confirming)}
        />
      )}
    </>
  );
}
