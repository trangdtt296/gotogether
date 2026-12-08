"use client";

import { keepPreviousData, useMutation, useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { DataTable, FilterBar, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Button, Drawer, Dropdown, toast } from "@/components/ui";
import { toVnLocal, formatVnDateTime } from "@/features/legal/effective-time";
import { actionLabel, targetText, targetTypeLabel } from "@/features/audit/labels";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { ADMIN_ROLES, ROLE_LABEL, type AdminRole } from "@/lib/auth/permissions";
import { API_PROXY_PATH } from "@/lib/env";
import { errorMessageOf, NetworkError, toApiError } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { requireMsg } from "@/lib/messages";
import styles from "./audit.module.css";

type Entry = Schema<"AuditLogResponse">;

const FILTER_KEYS = [
  "range",
  "from",
  "to",
  "actorId",
  "role",
  "action",
  "targetType",
  "targetId",
] as const;

const RANGES = [
  { value: "7", label: "7 ngày gần nhất" },
  { value: "30", label: "30 ngày gần nhất" },
  { value: "90", label: "90 ngày gần nhất" },
  { value: "365", label: "1 năm gần nhất" },
  { value: "custom", label: "Chọn ngày" },
];

const daysAgo = (days: number) =>
  toVnLocal(new Date(Date.now() - days * 24 * 60 * 60 * 1000)).slice(0, 10);

/** V-01: từ ngày không được cách đến ngày quá 1 năm. */
function overOneYear(from?: string, to?: string): boolean {
  if (!from) return false;
  const limit = new Date(`${to || daysAgo(0)}T00:00:00Z`);
  limit.setUTCFullYear(limit.getUTCFullYear() - 1);
  return new Date(`${from}T00:00:00Z`) < limit;
}

const roleLabel = (role?: string | null) => (role ? (ROLE_LABEL[role as AdminRole] ?? role) : null);

/** ADM-25: bảng nhật ký chỉ đọc (BR-01), lọc trên URL, xem chi tiết cũ → mới, xuất CSV. */
export function AuditLogScreen() {
  const list = useListParams(FILTER_KEYS, { defaultPageSize: 20 });
  const { filters, page, pageSize } = list.params;
  const [viewing, setViewing] = useState<Entry | null>(null);

  // A1: mở từ một đối tượng thì tìm trong cả năm, không chỉ 7 ngày
  const range = filters.range ?? (filters.targetId || filters.targetType ? "365" : "7");
  const custom = range === "custom";
  const from = custom ? filters.from : daysAgo(Number(range));
  const to = custom ? filters.to : undefined;
  const rangeError = overOneYear(from, to) ? requireMsg("MSG-A25-03").body : undefined;

  const query = {
    from,
    to,
    actorId: filters.actorId,
    role: filters.role,
    action: filters.action,
    targetType: filters.targetType,
    targetId: filters.targetId,
  };

  const logs = useQuery({
    queryKey: ["admin", "audit-logs", query, page, pageSize],
    queryFn: () =>
      unwrap(
        api.GET("/admin/audit-logs", { params: { query: { ...query, page, size: pageSize } } }),
      ),
    enabled: !rangeError,
    placeholderData: keepPreviousData,
  });
  const options = useQuery({
    queryKey: ["admin", "audit-logs", "filters"],
    queryFn: () => unwrap(api.GET("/admin/audit-logs/filters")),
  });

  // AC-03, A2: tải file CSV các dòng đang lọc
  const exportCsv = useMutation({
    mutationFn: async () => {
      const search = new URLSearchParams(
        Object.entries(query).filter((e): e is [string, string] => Boolean(e[1])),
      );
      const response = await fetch(`${API_PROXY_PATH}/admin/audit-logs/export?${search}`).catch(
        () => {
          throw new NetworkError();
        },
      );
      if (!response.ok) throw toApiError(response.status, await response.json().catch(() => null));
      const url = URL.createObjectURL(await response.blob());
      const link = document.createElement("a");
      link.href = url;
      link.download = `audit-log-${daysAgo(0)}.csv`;
      link.click();
      URL.revokeObjectURL(url);
    },
    onSuccess: () => void logs.refetch(),
    onError: (error) => toast({ tone: "danger", title: errorMessageOf(error) }),
  });

  const columns: Column<Entry>[] = [
    {
      key: "time",
      header: "Thời gian",
      width: 160,
      cell: (r) => formatVnDateTime(r.occurredAt),
    },
    {
      key: "actor",
      header: "Tài khoản",
      cell: (r) => (
        <>
          <span className={styles.line}>{r.actor}</span>
          <span className={styles.muted}>{roleLabel(r.actorRole)}</span>
        </>
      ),
    },
    { key: "ip", header: "IP", mono: true, width: 170, cell: (r) => r.ipAddress ?? "—" },
    { key: "action", header: "Thao tác", cell: (r) => actionLabel(r.action) },
    { key: "target", header: "Đối tượng", cell: (r) => targetText(r) },
  ];

  const select = (
    key: "actorId" | "role" | "action" | "targetType",
    label: string,
    choices: { value: string; label: string }[],
  ) => (
    <Dropdown
      aria-label={label}
      className={styles.filter}
      clearable
      placeholder={`${label}: Tất cả`}
      value={filters[key] ?? ""}
      onValueChange={(v) => list.setFilter(key, v)}
      options={choices}
    />
  );

  const total = logs.data?.totalItems ?? 0;

  return (
    <>
      <PageHeader
        title="Nhật ký quản trị"
        description="Ai làm gì, lúc nào, trên đối tượng nào. Chỉ đọc, không ai sửa hay xóa được."
        actions={
          <Button
            variant="secondary"
            loading={exportCsv.isPending}
            disabled={total === 0 || !!rangeError}
            onClick={() => exportCsv.mutate()}
          >
            Xuất CSV
          </Button>
        }
      />
      <div className={styles.stack}>
        <FilterBar activeCount={list.activeCount} onClear={list.clearFilters}>
          <Dropdown
            aria-label="Khoảng thời gian"
            className={styles.filter}
            value={range}
            onValueChange={(v) => list.setFilter("range", v)}
            options={RANGES}
          />
          {custom && (
            <>
              <input
                type="date"
                aria-label="Từ ngày"
                className={styles.input}
                value={filters.from ?? ""}
                onChange={(e) => list.setFilter("from", e.target.value)}
              />
              <input
                type="date"
                aria-label="Đến ngày"
                className={styles.input}
                value={filters.to ?? ""}
                onChange={(e) => list.setFilter("to", e.target.value)}
              />
            </>
          )}
          {select(
            "actorId",
            "Tài khoản",
            (options.data?.accounts ?? []).map((a) => ({ value: a.id, label: a.email })),
          )}
          {select(
            "role",
            "Vai trò",
            ADMIN_ROLES.map((r) => ({ value: r, label: ROLE_LABEL[r] })),
          )}
          {select(
            "action",
            "Thao tác",
            (options.data?.actions ?? []).map((a) => ({ value: a, label: actionLabel(a) })),
          )}
          {select(
            "targetType",
            "Đối tượng",
            (options.data?.targetTypes ?? []).map((t) => ({
              value: t,
              label: targetTypeLabel(t),
            })),
          )}
          <TargetIdInput
            // Đổi bộ lọc từ ngoài (Xóa lọc, mở từ đối tượng) thì ô nhận giá trị mới
            key={filters.targetId ?? ""}
            value={filters.targetId ?? ""}
            onChange={(v) => list.setFilter("targetId", v)}
          />
        </FilterBar>
        {rangeError && (
          <p className={styles.error} role="alert">
            {rangeError}
          </p>
        )}

        <DataTable
          label="Nhật ký quản trị"
          columns={columns}
          rows={rangeError ? [] : logs.data?.items}
          getRowId={(r) => String(r.id)}
          loading={logs.isLoading}
          error={
            logs.error
              ? {
                  message:
                    logs.error instanceof NetworkError
                      ? requireMsg("MSG-A25-02").body
                      : errorMessageOf(logs.error),
                  onRetry: () => logs.refetch(),
                }
              : undefined
          }
          // E1
          empty={{ title: requireMsg("MSG-A25-01").body, description: "Thử nới khoảng thời gian." }}
          onRowClick={setViewing}
          activeRowId={viewing ? String(viewing.id) : undefined}
        />
        <Pagination
          page={page}
          pageSize={pageSize}
          total={total}
          onPageChange={list.setPage}
          onPageSizeChange={list.setPageSize}
        />
      </div>

      {viewing && <EntryDetail entry={viewing} onClose={() => setViewing(null)} />}
    </>
  );
}

/** Ô "Mã đối tượng": lọc khi gõ xong (Enter hoặc rời ô). */
function TargetIdInput({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  const [text, setText] = useState(value);
  const apply = () => text.trim() !== value && onChange(text.trim());
  return (
    <input
      aria-label="Mã đối tượng"
      placeholder="Mã đối tượng"
      className={styles.input}
      value={text}
      onChange={(e) => setText(e.target.value)}
      onBlur={apply}
      onKeyDown={(e) => e.key === "Enter" && apply()}
    />
  );
}

/** AC-02: chi tiết so sánh cũ / mới đầy đủ. */
function EntryDetail({ entry, onClose }: { entry: Entry; onClose: () => void }) {
  const rows: [string, React.ReactNode][] = [
    ["Thời gian", formatVnDateTime(entry.occurredAt)],
    ["Tài khoản", [entry.actor, roleLabel(entry.actorRole)].filter(Boolean).join(" · ")],
    ["IP", entry.ipAddress ?? "—"],
    ["Đối tượng", targetText(entry)],
    ["Mã đối tượng", entry.targetId ?? "—"],
    ["Giá trị cũ", entry.oldValue ? <span className={styles.old}>{entry.oldValue}</span> : "—"],
    ["Giá trị mới", entry.newValue ? <span className={styles.new}>{entry.newValue}</span> : "—"],
    ["Lý do / ghi chú", entry.reason || "—"],
  ];
  return (
    <Drawer open onOpenChange={(open) => !open && onClose()} title={actionLabel(entry.action)}>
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
