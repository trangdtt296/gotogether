import styles from "./PageHeader.module.css";

/** Tiêu đề trang (admin-h1) + mô tả ngắn + vùng nút bên phải. */
export function PageHeader({
  title,
  description,
  actions,
  plain,
}: {
  title: string;
  description?: React.ReactNode;
  actions?: React.ReactNode;
  /** Không nền riêng: dùng khi nằm trong khối đầu trang của `Tabs`. */
  plain?: boolean;
}) {
  return (
    <div className={[styles.header, plain ? styles.plain : ""].join(" ")}>
      <div className={styles.text}>
        <h1 className={styles.title}>{title}</h1>
        {description && <p className={styles.description}>{description}</p>}
      </div>
      {actions && <div className={styles.actions}>{actions}</div>}
    </div>
  );
}
