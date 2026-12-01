import styles from "./PageHeader.module.css";

/** Tiêu đề trang + vùng nút bên phải (mockup: .hd). */
export function PageHeader({ title, actions }: { title: string; actions?: React.ReactNode }) {
  return (
    <div className={styles.header}>
      <h1>{title}</h1>
      <div className={styles.actions}>{actions}</div>
    </div>
  );
}
