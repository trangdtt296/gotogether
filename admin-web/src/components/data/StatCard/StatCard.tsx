import type { ReactNode } from "react";
import { Icon, Skeleton, type IconName } from "@/components/ui";
import styles from "./StatCard.module.css";

export interface StatCardProps {
  icon: IconName;
  /** Màu ô icon; chữ trên thẻ luôn nói rõ ý nghĩa, không chỉ dựa vào màu. */
  tone: "success" | "info" | "action";
  label: string;
  /** null = không có dữ liệu, hiện `emptyText`. */
  value: ReactNode | null;
  emptyText?: string;
  /** Dòng phụ dưới giá trị (thời điểm, liên kết). */
  meta?: ReactNode;
}

/** Thẻ trạng thái / số liệu: ô icon màu bên trái, nhãn và giá trị lớn bên phải. */
export function StatCard({ icon, tone, label, value, emptyText = "—", meta }: StatCardProps) {
  return (
    <div className={styles.card}>
      <span className={`${styles.icon} ${styles[tone]}`} aria-hidden>
        <Icon name={icon} size={32} />
      </span>
      <div className={styles.body}>
        <span className={styles.label}>{label}</span>
        {value === null ? (
          <span className={styles.empty}>{emptyText}</span>
        ) : (
          <span className={styles.value}>{value}</span>
        )}
        {value !== null && meta && <span className={styles.meta}>{meta}</span>}
      </div>
    </div>
  );
}

/** Hàng thẻ chia đều, tự xuống dòng khi hẹp. */
export function StatCardGroup({ children, loading }: { children?: ReactNode; loading?: boolean }) {
  return (
    <div className={styles.group} aria-busy={loading || undefined}>
      {loading
        ? [0, 1, 2].map((i) => (
            <div key={i} className={styles.card}>
              <Skeleton width={56} height={56} />
              <div className={styles.body}>
                <Skeleton width={96} height={14} />
                <Skeleton width={72} height={24} />
              </div>
            </div>
          ))
        : children}
    </div>
  );
}
