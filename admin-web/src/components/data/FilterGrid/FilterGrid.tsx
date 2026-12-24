import type { ReactNode } from "react";
import styles from "./FilterGrid.module.css";

/** Lưới ô lọc dùng chung: mọi ô rộng bằng nhau, tự giảm số cột khi hẹp (docs/conventions/web.md). */
export function FilterGrid({ children }: { children: ReactNode }) {
  return <div className={styles.grid}>{children}</div>;
}

/** Một ô lọc, nhãn nằm trên. Ô bên trong tự có tên bằng `aria-label`. */
export function FilterItem({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className={styles.item}>
      <span className={styles.label} aria-hidden>
        {label}
      </span>
      {children}
    </div>
  );
}
