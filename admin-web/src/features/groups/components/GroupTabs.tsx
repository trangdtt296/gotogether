"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import Link from "next/link";
import { useState } from "react";
import { DataTable, Pagination, type Column } from "@/components/data";
import { Badge, Button, Lightbox, TabPanel, Tabs } from "@/components/ui";
import { groupQueryKeys, type GroupDetail } from "@/features/groups/labels";
import { formatVnDate, formatVnDateTime } from "@/lib/effective-time";
import { DIFFICULTY_LABEL } from "@/features/missions/types";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { HISTORY_PARAMS, useHistoryTab, useUrlPaging } from "@/lib/list/use-url-state";
import { API_PROXY_PATH } from "@/lib/env";
import { errorMessageOf } from "@/lib/http";
import styles from "./groups.module.css";

const MEMBERS: Column<Schema<"AdminGroupMember">>[] = [
  {
    key: "name",
    header: "Thành viên",
    // Vai trò vào được ADM-17 đều vào được ADM-16; tài khoản đã xóa thì không còn hồ sơ
    cell: (m) =>
      m.accountDeleted ? (
        "Tài khoản đã xóa"
      ) : (
        <>
          <Link href={`/users?id=${m.userId}`}>{m.displayName ?? "Chưa đặt tên"}</Link>
          {m.username && <span className={styles.sub}>@{m.username}</span>}
        </>
      ),
  },
  {
    key: "role",
    header: "Vai trò",
    width: 140,
    cell: (m) => (m.leader ? <Badge tone="ink">Trưởng nhóm</Badge> : "Thành viên"),
  },
  { key: "joinedAt", header: "Vào nhóm", width: 120, cell: (m) => formatVnDate(m.joinedAt) },
  {
    key: "completions",
    header: "Lượt tham gia",
    numeric: true,
    width: 130,
    cell: (m) => m.completionCount,
  },
];

type CompletionRow = Schema<"GroupCompletionRow">;

const completionColumns = (onView: (row: CompletionRow) => void): Column<CompletionRow>[] => [
  { key: "at", header: "Thời điểm", width: 140, cell: (r) => formatVnDateTime(r.completedAt) },
  {
    key: "mission",
    header: "Nhiệm vụ",
    cell: (r) => (
      <>
        {r.missionCode} {r.missionTitle}
        <span className={styles.sub}>
          {r.seasonName} · {DIFFICULTY_LABEL[r.difficulty]}
        </span>
      </>
    ),
  },
  { key: "points", header: "Điểm", numeric: true, width: 70, cell: (r) => `+${r.points}` },
  { key: "stamps", header: "Tem", numeric: true, width: 70, cell: (r) => r.stampCount },
  {
    key: "status",
    header: "Trạng thái",
    width: 130,
    cell: (r) =>
      r.status === "CANCELLED" ? (
        <Badge tone="neutral">Bị hủy</Badge>
      ) : (
        <Badge tone="success">Hoàn thành</Badge>
      ),
  },
  {
    key: "photo",
    header: "Ảnh",
    width: 120,
    // BR-06: ảnh đã ẩn ở ADM-15 thì không xem lại ở đây
    cell: (r) =>
      r.photoHidden ? (
        "Đã ẩn"
      ) : (
        <Button
          size="sm"
          variant="secondary"
          aria-label={`Xem ảnh ${r.missionCode} ${r.missionTitle}`}
          onClick={() => onView(r)}
        >
          Xem ảnh
        </Button>
      ),
  },
];

const TABS = [
  { id: "members", label: "Thành viên" },
  { id: "completions", label: "Lượt hoàn thành" },
];

/** ADM-17 luồng chính 2. Tab Voucher phát triển sau (quyết định 04/12/2026). */
export function GroupTabs({ group }: { group: GroupDetail }) {
  const history = useHistoryTab(TABS.map((t) => t.id));
  return (
    <div className={styles.stack}>
      <Tabs label="Chi tiết nhóm" items={TABS} {...history}>
        <TabPanel value="members">
          <DataTable
            label="Thành viên"
            columns={MEMBERS}
            rows={group.members}
            getRowId={(m) => String(m.userId)}
            empty={{ title: "Không còn thành viên", description: "Mọi người đã rời nhóm." }}
          />
        </TabPanel>
        <TabPanel value="completions">
          <Completions id={group.id} />
        </TabPanel>
      </Tabs>
    </div>
  );
}

function Completions({ id }: { id: number }) {
  const {
    page,
    pageSize: size,
    setPage,
    setPageSize,
  } = useUrlPaging(HISTORY_PARAMS.page, HISTORY_PARAMS.size);
  const [viewing, setViewing] = useState<CompletionRow | null>(null);
  const rows = useQuery({
    queryKey: [...groupQueryKeys.detail(id), "completions", page, size],
    queryFn: () =>
      unwrap(
        api.GET("/admin/groups/{groupId}/completions", {
          params: { path: { groupId: id }, query: { page, size } },
        }),
      ),
    placeholderData: keepPreviousData,
    staleTime: 0,
  });
  const total = rows.data?.totalItems ?? 0;
  return (
    <>
      <DataTable
        label="Lượt hoàn thành"
        columns={completionColumns(setViewing)}
        rows={rows.data?.items}
        getRowId={(r) => String(r.completionId)}
        loading={rows.isLoading}
        refreshing={rows.isPlaceholderData}
        error={
          rows.error
            ? { message: errorMessageOf(rows.error), onRetry: () => rows.refetch() }
            : undefined
        }
        empty={{
          title: "Chưa hoàn thành nhiệm vụ nào",
          description: "Dữ liệu sẽ hiện ở đây khi có.",
        }}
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
      {viewing && (
        <Lightbox
          src={`${API_PROXY_PATH}/admin/groups/${id}/completions/${viewing.completionId}/photo`}
          alt={`Ảnh kép của nhiệm vụ ${viewing.missionTitle}`}
          onClose={() => setViewing(null)}
        />
      )}
    </>
  );
}
