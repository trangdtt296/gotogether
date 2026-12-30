"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { DataTable, FilterPanel, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Button, TabPanel, Tabs } from "@/components/ui";
import { formatVnDate } from "@/lib/effective-time";
import { dataExportQueryKeys, USER_STATUS, userQueryKeys } from "@/features/users/labels";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
import { HISTORY_PARAMS } from "@/lib/list/use-url-state";
import { requireMsg } from "@/lib/messages";
import { DataExportRequests } from "./DataExportRequests";
import { UserProfile } from "./UserProfile";
import styles from "./users.module.css";

type Row = Schema<"AdminUser">;

const FILTER_KEYS = ["q"] as const;

const COLUMNS: Column<Row>[] = [
  {
    key: "name",
    header: "Người dùng",
    cell: (r) => (
      <>
        <strong>{r.displayName ?? "Chưa đặt tên"}</strong>
        <span className={styles.sub}>
          {r.username ? `@${r.username} · ` : ""}
          {r.code}
        </span>
      </>
    ),
  },
  { key: "email", header: "Email", cell: (r) => r.email ?? "—" },
  { key: "city", header: "Thành phố", width: 160, cell: (r) => r.mainCityName ?? "—" },
  { key: "joinedAt", header: "Tham gia", width: 120, cell: (r) => formatVnDate(r.joinedAt) },
  {
    key: "status",
    header: "Trạng thái",
    width: 160,
    cell: (r) => <Badge tone={USER_STATUS[r.status].tone}>{USER_STATUS[r.status].label}</Badge>,
  },
];

/** ADM-16 Người dùng: danh sách, tìm rồi mở hồ sơ. Từ khóa và người đang mở giữ trên URL. */
export function UserScreen() {
  const router = useRouter();
  const pathname = usePathname();
  const search = useSearchParams();
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize } = list.params;
  const q = filters.q ?? "";
  const tab = search.get("tab") === "data-requests" ? "data-requests" : "search";

  const results = useQuery({
    queryKey: [...userQueryKeys.all, "search", q, page, pageSize],
    enabled: tab === "search", // ở tab kia, `page` trên URL là của bảng yêu cầu
    queryFn: () =>
      unwrap(api.GET("/admin/users", { params: { query: { q, page, size: pageSize } } })),
    placeholderData: keepPreviousData,
    staleTime: 0,
  });

  const pendingRequests = useQuery({
    queryKey: [...dataExportQueryKeys.all, "count"],
    queryFn: () =>
      unwrap(
        api.GET("/admin/data-export-requests", {
          params: { query: { pendingOnly: true, page: 1, size: 1 } },
        }),
      ),
    staleTime: 0,
    // Không đếm được thì chỉ ẩn số
    meta: { silentError: true },
  });

  const rows = results.data?.items;
  const total = results.data?.totalItems ?? 0;
  // Chỉ một người khớp thì mở luôn hồ sơ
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
      <PageHeader title="Người dùng" description="Tra cứu, khóa và mở khóa tài khoản người chơi." />
      <Tabs
        label="Người dùng"
        items={[
          { id: "search", label: "Danh sách người dùng" },
          {
            id: "data-requests",
            label: "Yêu cầu bản sao dữ liệu",
            count: pendingRequests.data?.totalItems,
          },
        ]}
        value={tab}
        onValueChange={(v) =>
          router.replace(v === "search" ? pathname : `${pathname}?tab=${v}`, { scroll: false })
        }
      >
        <TabPanel value="search">
          <div className={styles.stack}>
            <FilterPanel
              search={{
                key: "q",
                label: "Tìm kiếm",
                placeholder: "Tên đăng nhập, email, tên hiển thị, mã tài khoản",
              }}
              fields={[]}
              values={filters as Record<string, string>}
              onApply={list.setFilters}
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
                      Về danh sách người dùng
                    </Button>
                  </div>
                )}
                <UserProfile key={openId} id={openId} />
              </>
            ) : (
              <>
                <DataTable
                  label="Danh sách người dùng"
                  columns={COLUMNS}
                  rows={rows}
                  getRowId={(r) => String(r.id)}
                  loading={results.isLoading}
                  error={
                    results.error
                      ? { message: errorMessageOf(results.error), onRetry: () => results.refetch() }
                      : undefined
                  }
                  // E1
                  empty={
                    q
                      ? {
                          title: requireMsg("MSG-A16-03").body,
                          description: "Kiểm tra lại từ khóa. Email phải nhập đầy đủ.",
                        }
                      : {
                          title: "Chưa có người dùng nào",
                          description: "Người dùng sẽ hiện ở đây khi đăng ký.",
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
        </TabPanel>
        <TabPanel value="data-requests">
          <DataExportRequests onOpenUser={(id) => router.push(`${pathname}?id=${id}`)} />
        </TabPanel>
      </Tabs>
    </>
  );
}
