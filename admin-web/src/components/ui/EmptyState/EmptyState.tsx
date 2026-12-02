import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import styles from "./EmptyState.module.css";

export interface EmptyStateProps {
  title: string;
  /** Trả lời "vì sao trống" VÀ "làm gì tiếp". */
  description: React.ReactNode;
  icon?: IconName;
  /** 1 nút chính + tối đa 1 nút phụ. */
  action?: React.ReactNode;
  secondaryAction?: React.ReactNode;
}

/**
 * Trạng thái trống (design system · EmptyState). Phân biệt: chưa có dữ liệu (nút tạo) · không có
 * kết quả sau khi lọc (nêu bộ lọc + Xóa lọc). Lỗi tải KHÔNG dùng EmptyState – dùng Banner danger.
 */
export function EmptyState({
  title,
  description,
  icon = "passport",
  action,
  secondaryAction,
}: EmptyStateProps) {
  return (
    <div className={styles.empty}>
      <span className={styles.art}>
        <Icon name={icon} size={32} />
      </span>
      <h3 className={styles.title}>{title}</h3>
      <p className={styles.description}>{description}</p>
      {(action || secondaryAction) && (
        <div className={styles.actions}>
          {action}
          {secondaryAction}
        </div>
      )}
    </div>
  );
}
