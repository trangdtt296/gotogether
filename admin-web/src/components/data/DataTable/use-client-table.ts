"use client";

import { useState } from "react";
import type { PageSize } from "@/components/data/Pagination/Pagination";
import { foldText } from "@/lib/text";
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
 * Danh sách lớn thì làm ở API với `useListParams` (docs/conventions/web.md).
 */
export function useClientTable<T>(rows: T[] | undefined, options: ClientTableOptions<T>) {
  const { columns, searchText, filters = [] } = options;
  const [query, setQuery] = useState("");
  const [values, setValues] = useState<Record<string, string>>({});
  const [sort, setSort] = useState<SortState | undefined>();
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState<PageSize>(10);

  const q = foldText(query.trim());
  let result = rows?.filter(
    (row) =>
      foldText(searchText(row)).includes(q) &&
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
  if (q) activeFilters.unshift(`Từ khóa: ${query.trim()}`);
  const clear = () => {
    setQuery("");
    setValues({});
    setPage(1);
  };

  return {
    table: {
      rows: result?.slice((current - 1) * pageSize, current * pageSize),
      sort,
      onSortChange: setSort,
      activeFilters,
      onClearFilters: clear,
    },
    filterPanel: {
      fields: filters.map(({ key, label, options }) => ({ key, label, options })),
      values: query ? { ...values, q: query } : values,
      onApply: ({ q: text = "", ...rest }: Record<string, string>) => {
        setQuery(text);
        setValues(rest);
        setPage(1);
      },
    },
    pagination: {
      page: current,
      pageSize,
      total,
      onPageChange: setPage,
      onPageSizeChange: (size: PageSize) => {
        setPageSize(size);
        setPage(1);
      },
    },
  };
}
