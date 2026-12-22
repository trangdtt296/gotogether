import styles from "./Skeleton.module.css";

/**
 * Khối chờ tải (design system · Skeleton): nền surface-sunken, nhịp 1200ms, đứng yên khi giảm
 * chuyển động. Giữ đúng kích thước nội dung thật để layout không nhảy.
 */
export function Skeleton({
  width = "100%",
  height = 16,
  radius = "var(--radius-xs)",
}: {
  width?: number | string;
  height?: number | string;
  radius?: string;
}) {
  return (
    <span className={styles.skeleton} style={{ width, height, borderRadius: radius }} aria-hidden />
  );
}
