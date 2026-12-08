"use client";

import { Button, Dropdown } from "@/components/ui";
import styles from "./Pagination.module.css";

export const PAGE_SIZES = [10, 20, 50, 100] as const;
export type PageSize = (typeof PAGE_SIZES)[number];

export interface PaginationProps {
  /** Trang hiện tại, bắt đầu từ 1. */
  page: number;
  pageSize: PageSize;
  total: number;
  onPageChange: (page: number) => void;
  onPageSizeChange?: (size: PageSize) => void;
}

/** Số trang cần hiện: đầu, cuối, quanh trang hiện tại; `null` = dấu "…". */
export function pageItems(page: number, pages: number): (number | null)[] {
  if (pages <= 7) return Array.from({ length: pages }, (_, i) => i + 1);
  let start = Math.max(2, Math.min(page - 1, pages - 4));
  let end = Math.min(pages - 1, Math.max(page + 1, 5));
  // "…" chỉ dùng khi ẩn từ 2 trang trở lên
  if (start === 3) start = 2;
  if (end === pages - 2) end = pages - 1;
  const middle = Array.from({ length: end - start + 1 }, (_, i) => start + i);
  return [1, start > 2 ? null : [], middle, end < pages - 1 ? null : [], pages].flat();
}

/** Phân trang dưới bảng: cỡ trang 10 / 20 / 50 / 100 bên trái, số trang bên phải. */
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
      <div className={styles.summary}>
        {onPageSizeChange && (
          <div className={styles.size}>
            <span>Hiển thị</span>
            <Dropdown
              aria-label="Số dòng mỗi trang"
              className={styles.sizeSelect}
              value={String(pageSize)}
              onValueChange={(v) => onPageSizeChange(Number(v) as PageSize)}
              options={PAGE_SIZES.map((s) => ({ value: String(s), label: String(s) }))}
            />
            <span>dòng mỗi trang</span>
          </div>
        )}
        <span className={styles.range}>
          {from}–{to} / {total}
        </span>
      </div>
      <Button
        variant="ghost"
        size="sm"
        iconOnly
        icon="chevron-right"
        className={styles.flip}
        aria-label="Trang trước"
        disabled={page <= 1}
        onClick={() => onPageChange(page - 1)}
      />
      {pageItems(page, pages).map((item, index) =>
        item === null ? (
          <span key={`gap-${index}`} className={styles.page} aria-hidden>
            …
          </span>
        ) : (
          <button
            key={item}
            type="button"
            className={[styles.page, item === page ? styles.current : ""].join(" ")}
            aria-label={`Trang ${item}`}
            aria-current={item === page ? "page" : undefined}
            onClick={() => onPageChange(item)}
          >
            {item}
          </button>
        ),
      )}
      <Button
        variant="ghost"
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
