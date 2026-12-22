"use client";

import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { useMemo } from "react";
import type { PageSize } from "@/components/data/Pagination/Pagination";
import {
  type ListParams,
  type ListParamsOptions,
  parseListParams,
  toListSearch,
} from "./list-params";

/**
 * Trạng thái màn danh sách trên URL (khuôn chung cho mọi màn ADM có bảng):
 *
 * ```tsx
 * const list = useListParams(["status", "q"] as const, { defaultSort: "createdAt,desc" });
 * const query = useMissions(list.params); // queryKey có list.params
 * <DataTable activeFilters={list.activeFilterLabels(LABELS)} onClearFilters={list.clearFilters} … />
 * <Pagination page={list.params.page} onPageChange={list.setPage} … />
 * ```
 *
 * Đổi bộ lọc, sắp xếp, cỡ trang thì về trang 1. Dùng `router.replace` nên không thêm lịch sử cho
 * mỗi lần gõ lọc.
 */
export function useListParams<F extends string>(
  filterKeys: readonly F[],
  options: ListParamsOptions = {},
) {
  const search = useSearchParams();
  const router = useRouter();
  const pathname = usePathname();
  const { defaultPageSize, defaultSort } = options;
  const key = filterKeys.join(",");

  const params = useMemo(
    () =>
      parseListParams(new URLSearchParams(search), filterKeys, { defaultPageSize, defaultSort }),
    // filterKeys so theo nội dung (`key`), không theo tham chiếu mảng
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [search, key, defaultPageSize, defaultSort],
  );

  const replace = (next: ListParams<F>) => {
    const qs = toListSearch(next, { defaultPageSize, defaultSort }).toString();
    router.replace(qs ? `${pathname}?${qs}` : pathname, { scroll: false });
  };

  const activeCount = Object.keys(params.filters).length;
  const [sortKey, direction] = params.sort?.split(",") ?? [];

  return {
    params,
    activeCount,
    /** Sắp xếp ở API: truyền thẳng `sort` và `onSortChange` này cho `DataTable`. */
    sortState: sortKey
      ? { key: sortKey, direction: direction === "desc" ? ("desc" as const) : ("asc" as const) }
      : undefined,
    setSortState: (next: { key: string; direction: "asc" | "desc" } | undefined) =>
      replace({ ...params, sort: next && `${next.key},${next.direction}`, page: 1 }),
    setPage: (page: number) => replace({ ...params, page }),
    setPageSize: (pageSize: PageSize) => replace({ ...params, pageSize, page: 1 }),
    setSort: (sort: string | undefined) => replace({ ...params, sort, page: 1 }),
    setFilter: (name: F, value: string | undefined) =>
      replace({
        ...params,
        filters: { ...params.filters, [name]: value?.trim() || undefined },
        page: 1,
      }),
    /** Thay toàn bộ bộ lọc một lần (`FilterPanel`); khóa không khai báo thì bỏ. */
    setFilters: (next: Record<string, string>) =>
      replace({
        ...params,
        filters: Object.fromEntries(
          filterKeys.flatMap((k) => (next[k]?.trim() ? [[k, next[k].trim()]] : [])),
        ) as ListParams<F>["filters"],
        page: 1,
      }),
    clearFilters: () => replace({ ...params, filters: {}, page: 1 }),
    /** Nhãn các bộ lọc đang bật cho `DataTable.activeFilters`, vd `["Trạng thái: Đang chạy"]`. */
    activeFilterLabels: (labels: Record<F, string>, format?: (name: F, value: string) => string) =>
      (Object.entries(params.filters) as [F, string][]).map(
        ([name, value]) => `${labels[name]}: ${format ? format(name, value) : value}`,
      ),
  };
}
