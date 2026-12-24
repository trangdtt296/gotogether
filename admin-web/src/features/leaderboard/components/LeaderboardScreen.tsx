"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import Link from "next/link";
import { useState } from "react";
import { DataTable, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Dropdown, Icon } from "@/components/ui";
import { listEmptyText, listPlaceholder } from "@/components/ui/Dropdown/listText";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { requireMsg } from "@/lib/messages";
import styles from "./leaderboard.module.css";

type Entry = Schema<"AdminLeaderboardEntry">;

const FILTER_KEYS = ["cityId", "seasonId"] as const;

/** Vị trí đang xem của bảng: đổi thành phố, mùa, trang thì đóng danh sách thành viên. */
const viewKey = (...parts: (string | number | undefined)[]) => parts.join("/");

/** ADM-27 Bảng xếp hạng: chỉ xem, thành phố / mùa / trang giữ trên URL. */
export function LeaderboardScreen() {
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize } = list.params;
  const [open, setOpen] = useState<{ view: string; groupIds: ReadonlySet<number> }>({
    view: "",
    groupIds: new Set(),
  });

  const query = {
    cityId: filters.cityId ? Number(filters.cityId) : undefined,
    seasonId: filters.seasonId ? Number(filters.seasonId) : undefined,
  };
  const board = useQuery({
    queryKey: ["leaderboard", query, page, pageSize],
    queryFn: () =>
      unwrap(
        api.GET("/admin/leaderboard", { params: { query: { ...query, page, size: pageSize } } }),
      ),
    placeholderData: keepPreviousData,
    // Luôn lấy số mới khi mở; không hỏi định kỳ để phiên vẫn hết hạn khi bỏ đó (ADM-01 BR-05)
    staleTime: 0,
  });

  const data = board.data;
  const city = data?.cities.find((c) => c.id === data.cityId);
  const season = data?.seasons.find((s) => s.id === data.seasonId);
  const view = viewKey(filters.cityId, filters.seasonId, page, pageSize);
  const openIds = open.view === view ? open.groupIds : new Set<number>();

  // AC-03
  const toggle = (entry: Entry) => {
    const next = new Set(openIds);
    if (!next.delete(entry.groupId)) next.add(entry.groupId);
    setOpen({ view, groupIds: next });
  };

  const columns: Column<Entry>[] = [
    { key: "rank", header: "Hạng", width: 90, cell: (e) => `#${e.rank}` },
    {
      key: "name",
      header: "Tên nhóm",
      cell: (e) => {
        const expanded = openIds.has(e.groupId);
        return (
          <>
            <button
              type="button"
              className={styles.group}
              aria-expanded={expanded}
              // Dòng cũng bấm được, chặn để không đóng mở hai lần
              onClick={(event) => {
                event.stopPropagation();
                toggle(e);
              }}
            >
              <Icon
                name="chevron-right"
                size={16}
                className={expanded ? styles.expanded : styles.collapsed}
              />
              <span className={styles.name}>{e.name}</span>
            </button>
            {expanded && (
              <ul className={styles.members} aria-label={`Thành viên nhóm ${e.name}`}>
                {e.members.map((m, index) => (
                  <li key={index}>
                    {m.name}
                    {m.leader && <Badge tone="ink">Trưởng nhóm</Badge>}
                  </li>
                ))}
                <li>
                  {/* Vai trò vào được ADM-27 đều vào được ADM-17 */}
                  <Link href={`/groups?id=${e.groupId}`} onClick={(ev) => ev.stopPropagation()}>
                    Xem chi tiết nhóm
                  </Link>
                </li>
              </ul>
            )}
          </>
        );
      },
    },
    {
      key: "members",
      header: "Thành viên",
      numeric: true,
      width: 130,
      cell: (e) => e.members.length,
    },
    { key: "points", header: "Điểm", numeric: true, width: 110, cell: (e) => e.points },
  ];

  // E1, E2; chưa có thành phố nào thì nói đúng lý do đó
  const emptyText =
    data &&
    (data.cities.length === 0
      ? "Chưa có thành phố nào."
      : requireMsg(season ? "MSG-A27-01" : "MSG-A27-02").body.replace(
          "{thành phố}",
          city?.name ?? "Thành phố",
        ));

  return (
    <>
      <PageHeader title="Bảng xếp hạng" description="Nhóm chơi và thứ hạng của từng mùa." />
      <div className={styles.stack}>
        <div className={styles.toolbar}>
          <label className={styles.filter}>
            <span>Thành phố</span>
            <Dropdown
              aria-label="Thành phố"
              className={styles.select}
              placeholder={listPlaceholder(board, "Chọn thành phố")}
              emptyText={listEmptyText(board, "Chưa có thành phố nào")}
              value={data?.cityId ? String(data.cityId) : ""}
              // AC-01: bỏ mùa đang chọn để máy chủ chọn lại theo BR-02
              onValueChange={(cityId) => list.setFilters({ cityId })}
              options={(data?.cities ?? []).map((c) => ({ value: String(c.id), label: c.name }))}
            />
          </label>
          <label className={styles.filter}>
            <span>Mùa</span>
            <Dropdown
              aria-label="Mùa"
              className={styles.select}
              placeholder={listPlaceholder(board, "Chọn mùa")}
              emptyText={listEmptyText(
                board,
                city ? "Thành phố này chưa có mùa để xem" : "Chọn thành phố trước",
              )}
              value={season ? String(season.id) : ""}
              // AC-02
              onValueChange={(seasonId) =>
                list.setFilters({ cityId: String(data?.cityId ?? ""), seasonId })
              }
              options={(data?.seasons ?? []).map((s) => ({
                value: String(s.id),
                label: s.running ? `${s.name} (đang chạy)` : s.name,
              }))}
            />
          </label>
        </div>

        {data && season && (
          <div className={styles.summary}>
            <Badge tone={season.running ? "success" : "neutral"}>
              {season.running ? "Đang chạy" : "Đã kết thúc"}
            </Badge>
            {/* BR-07 */}
            {data.settling && <Badge tone="warning">Đang chốt kết quả</Badge>}
            {/* BR-04 */}
            <span>
              Số nhóm đã chơi: <strong>{data.totalItems}</strong>
            </span>
          </div>
        )}

        <DataTable
          label="Bảng xếp hạng"
          columns={columns}
          rows={data?.items}
          getRowId={(e) => String(e.groupId)}
          loading={board.isLoading}
          error={
            board.error
              ? { message: errorMessageOf(board.error), onRetry: () => board.refetch() }
              : undefined
          }
          empty={{ title: emptyText ?? "", description: null }}
          onRowClick={toggle}
        />
        <Pagination
          page={page}
          pageSize={pageSize}
          total={data?.totalItems ?? 0}
          onPageChange={list.setPage}
          onPageSizeChange={list.setPageSize}
        />
      </div>
    </>
  );
}
