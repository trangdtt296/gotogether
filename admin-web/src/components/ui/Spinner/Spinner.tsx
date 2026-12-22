import styles from "./Spinner.module.css";

/** Vòng quay nhỏ – chỉ dùng trong nút (loading) hoặc chỗ chờ ngắn, không dùng cho cả danh sách. */
export function Spinner({ size = 16, label }: { size?: 16 | 20 | 24; label?: string }) {
  return (
    <span
      className={styles.spinner}
      style={{ width: size, height: size }}
      role={label ? "status" : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
    />
  );
}
