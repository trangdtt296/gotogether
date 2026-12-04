import { Button } from "@/components/ui";
import { DATA_TEXT } from "@/components/data/texts";
import styles from "./FilterBar.module.css";

export interface FilterBarProps {
  /** Các ô lọc (Input / Select…), mỗi ô gọi `list.setFilter(...)` của `useListParams`. */
  children: React.ReactNode;
  /** Số bộ lọc đang bật (`list.activeCount`): có bộ lọc thì hiện nút "Xóa lọc". */
  activeCount?: number;
  onClear?: () => void;
  /** Nút bên phải, vd "Xuất CSV". */
  actions?: React.ReactNode;
}

/** Hàng bộ lọc phía trên bảng (khuôn màn danh sách, xem docs/conventions/web.md). */
export function FilterBar({ children, activeCount = 0, onClear, actions }: FilterBarProps) {
  return (
    <div className={styles.bar} role="search" aria-label={DATA_TEXT.filters}>
      <div className={styles.filters}>{children}</div>
      {activeCount > 0 && onClear && (
        <Button variant="ghost" size="sm" onClick={onClear}>
          {DATA_TEXT.clearFilters}
        </Button>
      )}
      {actions && <div className={styles.actions}>{actions}</div>}
    </div>
  );
}
