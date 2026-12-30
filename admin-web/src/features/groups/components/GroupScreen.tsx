"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { DataTable, FilterPanel, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Button } from "@/components/ui";
import { GROUP_STATUS, groupQueryKeys } from "@/features/groups/labels";
import { formatVnDate } from "@/lib/effective-time";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { HISTORY_PARAMS } from "@/lib/list/use-url-state";
import { requireMsg } from "@/lib/messages";
import { GroupProfile } from "./GroupProfile";
import styles from "./groups.module.css";

type Row = Schema<"AdminGroup">;

const FILTER_KEYS = ["q", "cityId"] as const;

const COLUMNS: Column<Row>[] = [
  {
    key: "name",
    header: "Nhóm",
    cell: (r) => (
      <>
        <strong>{r.name}</strong>
        <span className={styles.sub}>Mã {r.inviteCode}</span>
      </>
    ),
  },
  { key: "city", header: "Thành phố", width: 150, cell: (r) => r.cityName },
  { key: "leader", header: "Trưởng nhóm", width: 180, cell: (r) => r.leaderName ?? "—" },
  { key: "members", header: "Thành viên", numeric: true, width: 120, cell: (r) => r.memberCount },
  { key: "createdAt", header: "Ngày tạo", width: 120, cell: (r) => formatVnDate(r.createdAt) },
  {
    key: "status",
    header: "Trạng thái",
    width: 140,
    cell: (r) => <Badge tone={GROUP_STATUS[r.status].tone}>{GROUP_STATUS[r.status].label}</Badge>,
  },
];

/** ADM-17 Nhóm: tìm rồi mở chi tiết. Từ khóa, thành phố và nhóm đang mở giữ trên URL. */
export function GroupScreen() {
  const router = useRouter();
  const pathname = usePathname();
  const search = useSearchParams();
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize } = list.params;
  const q = filters.q ?? "";
  const cityId = filters.cityId;

  const cities = useQuery({
    queryKey: [...groupQueryKeys.all, "cities"],
    queryFn: () => unwrap(api.GET("/admin/groups/cities")),
  });
  const results = useQuery({
    queryKey: [...groupQueryKeys.all, "search", q, cityId, page, pageSize],
    queryFn: () =>
      unwrap(
        api.GET("/admin/groups", {
          params: {
            query: { q, cityId: cityId ? Number(cityId) : undefined, page, size: pageSize },
          },
        }),
      ),
    placeholderData: keepPreviousData,
    staleTime: 0,
  });

  const rows = results.data?.items;
  const total = results.data?.totalItems ?? 0;
  // Chỉ một nhóm khớp từ khóa thì mở luôn chi tiết
  const openId =
    Number(search.get("id")) ||
    (q && total === 1 && !results.isPlaceholderData ? rows?.[0]?.id : undefined);

  const open = (id: number) => {
    const next = new URLSearchParams(search);
    for (const key of Object.values(HISTORY_PARAMS)) next.delete(key); // lịch sử của hồ sơ trước
    next.set("id", String(id));
    router.push(`${pathname}?${next}`, { scroll: false });
  };

  return (
    <>
      <PageHeader title="Nhóm" description="Tra cứu nhóm chơi, xử lý tên và ảnh nhóm vi phạm." />
      <div className={styles.stack}>
        <FilterPanel
          search={{ key: "q", label: "Tìm kiếm", placeholder: "Tên nhóm hoặc mã 6 ký tự" }}
          values={filters as Record<string, string>}
          onApply={list.setFilters}
          fields={[
            {
              key: "cityId",
              label: "Thành phố",
              options: (cities.data ?? []).map((c) => ({ value: String(c.id), label: c.name })),
            },
          ]}
        />

        {openId ? (
          <>
            {(!q || total !== 1) && (
              <div>
                <Button
                  size="sm"
                  variant="ghost"
                  icon="arrow-left"
                  onClick={() => list.setPage(page)}
                >
                  Về danh sách nhóm
                </Button>
              </div>
            )}
            <GroupProfile key={openId} id={openId} />
          </>
        ) : (
          <>
            <DataTable
              label="Danh sách nhóm"
              columns={COLUMNS}
              rows={rows}
              getRowId={(r) => String(r.id)}
              loading={results.isLoading}
              error={
                results.error
                  ? { message: errorMessageOf(results.error), onRetry: () => results.refetch() }
                  : undefined
              }
              empty={
                q || cityId
                  ? {
                      title: requireMsg("MSG-A17-04").body,
                      description: "Kiểm tra lại từ khóa hoặc đổi thành phố.",
                    }
                  : {
                      title: "Chưa có nhóm nào",
                      description: "Nhóm sẽ hiện ở đây khi người chơi tạo.",
                    }
              }
              onRowClick={(r) => open(r.id)}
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
          </>
        )}
      </div>
    </>
  );
}
