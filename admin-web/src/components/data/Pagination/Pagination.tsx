"use client";

import { Button } from "@/components/ui";
import styles from "./Pagination.module.css";

export const PAGE_SIZES = [20, 50, 100] as const;
export type PageSize = (typeof PAGE_SIZES)[number];

export interface PaginationProps {
  /** Trang hiện tại, bắt đầu từ 1. */
  page: number;
  pageSize: PageSize;
  total: number;
  onPageChange: (page: number) => void;
  onPageSizeChange?: (size: PageSize) => void;
}

/** Phân trang bên phải bảng: nút 32px, cỡ trang 20 / 50 / 100 (design system · DataTable). */
export function Pagination({
  page,
  pageSize,
  total,
  onPageChange,
  onPageSizeChange,
}: PaginationProps) {
  const pages = Math.max(1, Math.ceil(total / pageSize));
  const from = total === 0 ? 0 : (page - 1) * pageSize + 1;
  const to = Math.min(total, page * pageSize);
  return (
    <nav className={styles.pagination} aria-label="Phân trang">
      <span className={styles.range}>
        {from}–{to} / {total}
      </span>
      {onPageSizeChange && (
        <label className={styles.size}>
          <span>Mỗi trang</span>
          <select
            value={pageSize}
            onChange={(e) => onPageSizeChange(Number(e.target.value) as PageSize)}
          >
            {PAGE_SIZES.map((s) => (
              <option key={s} value={s}>
                {s}
              </option>
            ))}
          </select>
        </label>
      )}
      <Button
        variant="secondary"
        size="sm"
        iconOnly
        icon="chevron-right"
        className={styles.flip}
        aria-label="Trang trước"
        disabled={page <= 1}
        onClick={() => onPageChange(page - 1)}
      />
      <span className={styles.current} aria-current="page">
        {page} / {pages}
      </span>
      <Button
        variant="secondary"
        size="sm"
        iconOnly
        icon="chevron-right"
        aria-label="Trang sau"
        disabled={page >= pages}
        onClick={() => onPageChange(page + 1)}
      />
    </nav>
  );
}
