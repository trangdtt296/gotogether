"use client";

import { useUrlPaging, useUrlState } from "@/lib/list/use-url-state";
import { textMatcher } from "@/lib/text";
import type { Column, SortState } from "./DataTable";

export interface TableFilter<T> {
  key: string;
  label: string;
  options: { value: string; label: string }[];
  match: (row: T, value: string) => boolean;
}

export interface ClientTableOptions<T> {
  columns: Column<T>[];
  /** Chữ được tìm trong mỗi dòng. */
  searchText: (row: T) => string;
  filters?: TableFilter<T>[];
}

const compare = (a: string | number, b: string | number) =>
  typeof a === "number" && typeof b === "number"
    ? a - b
    : String(a).localeCompare(String(b), "vi", { numeric: true });

/**
 * Tìm, lọc, sắp xếp, phân trang ngay trên trình duyệt, cho danh mục nhỏ mà API trả đủ một lần.
 * Từ khóa, bộ lọc, sắp xếp, trang nằm trên URL như `useListParams`. Danh sách lớn thì làm ở API với `useListParams` (docs/conventions/web.md).
 */
export function useClientTable<T>(rows: T[] | undefined, options: ClientTableOptions<T>) {
  const { columns, searchText, filters = [] } = options;
  const [search, setUrl] = useUrlState();
  const { page, pageSize, setPage, setPageSize } = useUrlPaging();
  const query = search.get("q") ?? "";
  const [sortKey, direction] = search.get("sort")?.split(",") ?? [];
  const sort: SortState | undefined = sortKey
    ? { key: sortKey, direction: direction === "desc" ? "desc" : "asc" }
    : undefined;

  // Giá trị lạ trên URL thì bỏ qua; danh sách lựa chọn còn đang tải thì chưa kết luận được
  const values: Record<string, string> = {};
  for (const { key, options: choices } of filters) {
    const value = search.get(key);
    if (value && (choices.length === 0 || choices.some((o) => o.value === value)))
      values[key] = value;
  }

  const matches = textMatcher(query);
  let result = rows?.filter(
    (row) =>
      matches(searchText(row)) &&
      filters.every((f) => !values[f.key] || f.match(row, values[f.key]!)),
  );
  const sortValue = columns.find((c) => c.key === sort?.key)?.sortValue;
  if (result && sortValue) {
    const sign = sort!.direction === "asc" ? 1 : -1;
    // Ô trống luôn nằm cuối, dù tăng hay giảm
    result = [...result].sort((a, b) => {
      const x = sortValue(a);
      const y = sortValue(b);
      if (x == null || y == null) return x == null ? (y == null ? 0 : 1) : -1;
      return compare(x, y) * sign;
    });
  }

  const total = result?.length ?? 0;
  const current = Math.min(page, Math.max(1, Math.ceil(total / pageSize)));
  const activeFilters = filters.flatMap((f) => {
    const option = f.options.find((o) => o.value === values[f.key]);
    return option ? [`${f.label}: ${option.label}`] : [];
  });
  if (query.trim()) activeFilters.unshift(`Từ khóa: ${query.trim()}`);
  /** Thay toàn bộ từ khóa và bộ lọc, về trang 1. */
  const apply = (next: Record<string, string>) =>
    setUrl({
      ...Object.fromEntries(["q", ...filters.map((f) => f.key)].map((k) => [k, next[k]?.trim()])),
      page: undefined,
    });

  return {
    table: {
      rows: result?.slice((current - 1) * pageSize, current * pageSize),
      sort,
      onSortChange: (next: SortState | undefined) =>
        setUrl({ sort: next && `${next.key},${next.direction}`, page: undefined }),
      activeFilters,
      onClearFilters: () => apply({}),
    },
    filterPanel: {
      fields: filters.map(({ key, label, options }) => ({ key, label, options })),
      values: query ? { ...values, q: query } : values,
      onApply: apply,
    },
    pagination: {
      page: current,
      pageSize,
      total,
      onPageChange: setPage,
      onPageSizeChange: setPageSize,
    },
  };
}
