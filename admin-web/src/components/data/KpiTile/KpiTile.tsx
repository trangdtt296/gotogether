import { Icon, Skeleton } from "@/components/ui";
import styles from "./KpiTile.module.css";

export interface KpiTileProps {
  label: string;
  /** Giá trị đã định dạng, vd "42%". null = chưa đủ dữ liệu (không hiện 0%). */
  value: string | null;
  /** Biến động: mũi tên + chữ, không chỉ màu. */
  delta?: { direction: "up" | "down" | "flat"; text: string };
  /** Thanh tiến trình có vạch ngưỡng go/kill (ADM-02): giá trị và ngưỡng theo %. */
  threshold?: { percent: number; target: number; label: string };
  loading?: boolean;
  /** Chữ khi chưa đủ dữ liệu (lấy từ MSG). */
  notEnoughDataText?: string;
}

/**
 * Thẻ chỉ số Dashboard go/kill (design system · KpiTile): nhãn admin-label, số display-xl tabular,
 * ngưỡng vẽ bằng vạch mốc có nhãn + chữ "Đạt / Chưa đạt ngưỡng" + icon.
 */
export function KpiTile({
  label,
  value,
  delta,
  threshold,
  loading,
  notEnoughDataText,
}: KpiTileProps) {
  if (loading) {
    return (
      <div className={styles.tile} aria-busy>
        <Skeleton width={96} height={12} />
        <Skeleton width={120} height={38} />
        <Skeleton height={8} />
      </div>
    );
  }
  const reached = threshold ? threshold.percent >= threshold.target : undefined;
  return (
    <div
      className={[
        styles.tile,
        reached === true ? styles.ok : reached === false ? styles.warn : "",
      ].join(" ")}
    >
      <span className={styles.label}>{label}</span>
      {value === null ? (
        <span className={styles.na}>{notEnoughDataText}</span>
      ) : (
        <span className={styles.value}>{value}</span>
      )}
      {delta && (
        <span className={styles.delta}>
          <span aria-hidden>
            {delta.direction === "up" ? "▲" : delta.direction === "down" ? "▼" : "▬"}
          </span>
          {delta.text}
        </span>
      )}
      {threshold && value !== null && (
        <div className={styles.threshold}>
          <div
            className={styles.bar}
            role="progressbar"
            aria-valuenow={threshold.percent}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-label={label}
          >
            <span
              className={styles.fill}
              style={{ width: `${Math.min(threshold.percent, 100)}%` }}
            />
            <span className={styles.mark} style={{ left: `${threshold.target}%` }} />
          </div>
          <span className={styles.status}>
            <Icon name={reached ? "check" : "warning"} size={16} />
            {threshold.label}
          </span>
        </div>
      )}
    </div>
  );
}
