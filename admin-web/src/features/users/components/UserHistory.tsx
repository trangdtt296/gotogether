"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import Link from "next/link";
import { DataTable, Pagination, type Column } from "@/components/data";
import { Badge, TabPanel, Tabs } from "@/components/ui";
import { formatVnDate, formatVnDateTime } from "@/lib/effective-time";
import { ACTION_LABEL, categoryLabel, STATUS } from "@/features/moderation/labels";
import { PROPOSAL_STATUS } from "@/features/proposals/status";
import { userQueryKeys } from "@/features/users/labels";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { HISTORY_PARAMS, useHistoryTab, useUrlPaging } from "@/lib/list/use-url-state";
import { useCan } from "@/lib/auth/session-context";
import { errorMessageOf } from "@/lib/http";
import styles from "./users.module.css";

interface Page<T> {
  items: T[];
  totalItems: number;
}

interface Paging {
  page: number;
  size: number;
}

const revoked = <Badge tone="neutral">Bị hủy</Badge>;

const GROUPS: Column<Schema<"UserGroupRow">>[] = [
  { key: "city", header: "Thành phố", width: 120, cell: (r) => r.cityName },
  {
    key: "name",
    header: "Nhóm",
    // Vai trò vào được ADM-16 đều vào được ADM-17
    cell: (r) => <Link href={`/groups?id=${r.groupId}`}>{r.groupName}</Link>,
  },
  {
    key: "role",
    header: "Vai trò",
    width: 120,
    cell: (r) => (r.role === "LEADER" ? "Trưởng nhóm" : "Thành viên"),
  },
  {
    key: "time",
    header: "Thời gian",
    width: 205,
    cell: (r) =>
      r.leftAt
        ? `${formatVnDate(r.joinedAt)} – ${formatVnDate(r.leftAt)}`
        : `Từ ${formatVnDate(r.joinedAt)}`,
  },
];

const COMPLETIONS: Column<Schema<"UserCompletionRow">>[] = [
  {
    key: "at",
    header: "Thời điểm",
    width: 140,
    cell: (r) => formatVnDateTime(r.completedAt),
  },
  { key: "mission", header: "Nhiệm vụ", cell: (r) => `${r.missionCode} ${r.missionTitle}` },
  { key: "group", header: "Nhóm", width: 110, cell: (r) => r.groupName },
  { key: "points", header: "Điểm", width: 60, cell: (r) => `+${r.points}` },
  {
    key: "status",
    header: "Trạng thái",
    width: 130,
    cell: (r) => (r.status === "CANCELLED" ? revoked : <Badge tone="success">Hoàn thành</Badge>),
  },
];

const STAMPS: Column<Schema<"UserStampRow">>[] = [
  { key: "at", header: "Nhận lúc", width: 140, cell: (r) => formatVnDateTime(r.awardedAt) },
  { key: "mission", header: "Tem", cell: (r) => r.missionTitle },
  {
    key: "season",
    header: "Mùa, nhóm",
    width: 180,
    cell: (r) => (
      <>
        {r.cityName} · {r.seasonName}
        <span className={styles.sub}>{r.groupName}</span>
      </>
    ),
  },
  {
    key: "status",
    header: "Trạng thái",
    width: 120,
    cell: (r) => (r.status === "REVOKED" ? revoked : <Badge tone="success">Đang giữ</Badge>),
  },
];

const VIOLATION_LABEL: Record<Schema<"UserViolationRow">["action"], string> = {
  ...ACTION_LABEL,
  UNLOCK_ACCOUNT: "Mở khóa tài khoản",
};

const VIOLATIONS: Column<Schema<"UserViolationRow">>[] = [
  { key: "at", header: "Thời điểm", width: 140, cell: (r) => formatVnDateTime(r.occurredAt) },
  { key: "action", header: "Xử lý", width: 150, cell: (r) => VIOLATION_LABEL[r.action] },
  {
    key: "note",
    header: "Nhiệm vụ, ghi chú",
    cell: (r) => (
      <span className={styles.wrap}>
        {[r.missionTitle, r.note].filter(Boolean).join(" · ") || "—"}
      </span>
    ),
  },
  { key: "admin", header: "Người xử lý", width: 100, cell: (r) => r.adminName },
];

const CONSENTS: Column<Schema<"UserConsentRow">>[] = [
  { key: "at", header: "Thời điểm", width: 140, cell: (r) => formatVnDateTime(r.consentedAt) },
  {
    key: "document",
    header: "Văn bản",
    cell: (r) =>
      r.documentType === "SENSITIVE_DATA"
        ? "Chính sách dữ liệu nhạy cảm"
        : "Điều khoản và quyền riêng tư",
  },
  { key: "version", header: "Phiên bản", width: 90, cell: (r) => r.versionNo },
  {
    key: "source",
    header: "Đồng ý khi",
    width: 160,
    cell: (r) => (r.source === "RECONSENT" ? "Điều khoản cập nhật" : "Đăng ký"),
  },
];

const TABS = [
  { id: "groups", label: "Nhóm" },
  { id: "completions", label: "Nhiệm vụ" },
  { id: "stamps", label: "Tem" },
  { id: "proposals", label: "Đề xuất" },
  { id: "reports", label: "Báo cáo" },
  { id: "violations", label: "Vi phạm" },
  { id: "consents", label: "Điều khoản" },
];

/** ADM-16 luồng chính 3. */
export function UserHistory({ id }: { id: number }) {
  const canProposals = useCan("ADM-06");
  const canReports = useCan("ADM-15");
  const history = useHistoryTab(TABS.map((t) => t.id));
  const at = (query: Paging) => ({ params: { path: { userId: id }, query } });

  const proposals: Column<Schema<"UserProposalRow">>[] = [
    { key: "at", header: "Gửi lúc", width: 140, cell: (r) => formatVnDateTime(r.submittedAt) },
    {
      key: "title",
      header: "Đề xuất",
      cell: (r) =>
        canProposals ? <Link href={`/proposals/${r.proposalId}`}>{r.title}</Link> : r.title,
    },
    { key: "city", header: "Thành phố", width: 110, cell: (r) => r.cityName },
    {
      key: "status",
      header: "Trạng thái",
      width: 140,
      cell: (r) =>
        r.status === "WITHDRAWN" ? (
          <Badge tone="neutral">Đã rút</Badge>
        ) : (
          <Badge tone={PROPOSAL_STATUS[r.status].tone}>{PROPOSAL_STATUS[r.status].label}</Badge>
        ),
    },
  ];
  const reports: Column<Schema<"UserReportRow">>[] = [
    { key: "at", header: "Gửi lúc", width: 140, cell: (r) => formatVnDateTime(r.sentAt) },
    { key: "category", header: "Danh mục", width: 150, cell: (r) => categoryLabel(r.category) },
    {
      key: "description",
      header: "Nội dung",
      cell: (r) => (
        <span className={styles.wrap}>
          {canReports ? (
            <Link href={`/moderation?queue=${r.queue}&status=ALL&id=${r.reportId}`}>
              {r.description}
            </Link>
          ) : (
            r.description
          )}
        </span>
      ),
    },
    {
      key: "status",
      header: "Trạng thái",
      width: 130,
      cell: (r) => <Badge tone={STATUS[r.status].tone}>{STATUS[r.status].label}</Badge>,
    },
  ];

  return (
    <div className={styles.history}>
      <Tabs label="Lịch sử của người dùng" items={TABS} {...history}>
        <HistoryTab
          id={id}
          tab="groups"
          empty="Chưa vào nhóm nào"
          columns={GROUPS}
          rowId={(r) => `${r.groupId}-${r.joinedAt}`}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/groups", at(q)))}
        />
        <HistoryTab
          id={id}
          tab="completions"
          empty="Chưa hoàn thành nhiệm vụ nào"
          columns={COMPLETIONS}
          rowId={(r) => String(r.completionId)}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/completions", at(q)))}
        />
        <HistoryTab
          id={id}
          tab="stamps"
          empty="Chưa có tem"
          columns={STAMPS}
          rowId={(r) => String(r.stampId)}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/stamps", at(q)))}
        />
        <HistoryTab
          id={id}
          tab="proposals"
          empty="Chưa gửi đề xuất nào"
          columns={proposals}
          rowId={(r) => String(r.proposalId)}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/proposals", at(q)))}
        />
        <HistoryTab
          id={id}
          tab="reports"
          empty="Chưa gửi báo cáo nào"
          columns={reports}
          rowId={(r) => String(r.reportId)}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/reports", at(q)))}
        />
        <HistoryTab
          id={id}
          tab="violations"
          empty="Chưa có vi phạm"
          columns={VIOLATIONS}
          rowId={(r) => String(r.actionId)}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/violations", at(q)))}
        />
        <HistoryTab
          id={id}
          tab="consents"
          empty="Chưa có lần đồng ý nào"
          columns={CONSENTS}
          rowId={(r) => String(r.consentId)}
          load={(q) => unwrap(api.GET("/admin/users/{userId}/consents", at(q)))}
        />
      </Tabs>
    </div>
  );
}

/** Một tab: chỉ tải khi mở (TabPanel không dựng nội dung tab đang ẩn). */
function HistoryTab<T>({ tab, ...rest }: HistoryTableProps<T>) {
  return (
    <TabPanel value={tab}>
      <HistoryTable tab={tab} {...rest} />
    </TabPanel>
  );
}

interface HistoryTableProps<T> {
  id: number;
  tab: string;
  empty: string;
  columns: Column<T>[];
  rowId: (row: T) => string;
  load: (paging: Paging) => Promise<Page<T>>;
}

function HistoryTable<T>({ id, tab, empty, columns, rowId, load }: HistoryTableProps<T>) {
  const {
    page,
    pageSize: size,
    setPage,
    setPageSize,
  } = useUrlPaging(HISTORY_PARAMS.page, HISTORY_PARAMS.size);
  const rows = useQuery({
    queryKey: [...userQueryKeys.detail(id), tab, page, size],
    queryFn: () => load({ page, size }),
    placeholderData: keepPreviousData,
    staleTime: 0,
  });
  const total = rows.data?.totalItems ?? 0;
  return (
    <>
      <DataTable
        label={TABS.find((t) => t.id === tab)?.label ?? tab}
        columns={columns}
        rows={rows.data?.items}
        getRowId={rowId}
        loading={rows.isLoading}
        refreshing={rows.isPlaceholderData}
        error={
          rows.error
            ? { message: errorMessageOf(rows.error), onRetry: () => rows.refetch() }
            : undefined
        }
        empty={{ title: empty, description: "Dữ liệu sẽ hiện ở đây khi có." }}
      />
      {total > size && (
        <Pagination
          page={page}
          pageSize={size}
          total={total}
          onPageChange={setPage}
          onPageSizeChange={setPageSize}
        />
      )}
    </>
  );
}
