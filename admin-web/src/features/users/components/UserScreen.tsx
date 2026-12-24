"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useState } from "react";
import { DataTable, Pagination, type Column } from "@/components/data";
import { PageHeader } from "@/components/layout";
import { Badge, Button, Card, EmptyState, Input, TabPanel, Tabs } from "@/components/ui";
import { formatVnDate } from "@/features/legal/effective-time";
import { dataExportQueryKeys, USER_STATUS, userQueryKeys } from "@/features/users/labels";
import { api, unwrap, type Schema } from "@/lib/api/client";
import { errorMessageOf } from "@/lib/http";
import { useListParams } from "@/lib/list/use-list-params";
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

/** ADM-16 Người dùng: tìm rồi mở hồ sơ. Từ khóa và người đang mở giữ trên URL. */
export function UserScreen() {
  const router = useRouter();
  const pathname = usePathname();
  const search = useSearchParams();
  const list = useListParams(FILTER_KEYS);
  const { filters, page, pageSize } = list.params;
  const q = filters.q ?? "";
  const [text, setText] = useState(q);
  const tab = search.get("tab") === "data-requests" ? "data-requests" : "search";

  const results = useQuery({
    queryKey: [...userQueryKeys.all, "search", q, page, pageSize],
    queryFn: () =>
      unwrap(api.GET("/admin/users", { params: { query: { q, page, size: pageSize } } })),
    enabled: q !== "",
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
    next.set("id", String(id));
    router.push(`${pathname}?${next}`, { scroll: false });
  };

  return (
    <>
      <PageHeader title="Người dùng" description="Tra cứu, khóa và mở khóa tài khoản người chơi." />
      <Tabs
        label="Người dùng"
        items={[
          { id: "search", label: "Tra cứu" },
          {
            id: "data-requests",
            label: "Yêu cầu dữ liệu",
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
            <form
              className={styles.search}
              role="search"
              onSubmit={(e) => {
                e.preventDefault();
                list.setFilter("q", text);
              }}
            >
              <Input
                name="q"
                label="Tìm người dùng"
                placeholder="Tên đăng nhập, email, tên hiển thị, mã tài khoản"
                autoComplete="off"
                value={text}
                onChange={(e) => setText(e.target.value)}
              />
              <Button type="submit" icon="search" disabled={!text.trim()}>
                Tìm
              </Button>
            </form>

            {openId ? (
              <>
                {q && total > 1 && (
                  <div>
                    <Button
                      size="sm"
                      variant="ghost"
                      icon="arrow-left"
                      onClick={() => list.setPage(page)}
                    >
                      Về {total} kết quả
                    </Button>
                  </div>
                )}
                <UserProfile key={openId} id={openId} />
              </>
            ) : q ? (
              <>
                <DataTable
                  label="Kết quả tìm người dùng"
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
                  empty={{
                    title: requireMsg("MSG-A16-03").body,
                    description: "Kiểm tra lại từ khóa. Email phải nhập đầy đủ.",
                  }}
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
            ) : (
              <Card>
                <EmptyState
                  icon="search"
                  title="Nhập từ khóa để tìm"
                  description="Tìm theo tên đăng nhập, email, tên hiển thị hoặc mã tài khoản (GT-000123)."
                />
              </Card>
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
