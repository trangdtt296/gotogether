import type { ReactNode } from "react";
import styles from "./FilterGrid.module.css";

/** Khung lọc dùng chung: ô rộng như nhau ở mọi màn, hết chỗ thì xuống hàng (docs/conventions/web.md). */
export function FilterGrid({ children }: { children: ReactNode }) {
  return <div className={styles.grid}>{children}</div>;
}

/** Phần đứng sau 2 ô lọc, lấp hết chỗ còn lại của hàng, vd tiến độ xếp lịch. Màn nhỏ chiếm cả hàng. */
export function FilterWide({ children }: { children: ReactNode }) {
  return <div className={styles.wide}>{children}</div>;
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
