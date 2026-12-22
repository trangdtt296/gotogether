import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import type { Tone } from "@/components/ui/Badge/Badge";
import styles from "./Banner.module.css";

const ICON: Record<Tone, IconName> = {
  success: "check",
  warning: "warning",
  danger: "warning",
  info: "bell",
  premium: "star",
  neutral: "bell",
  ink: "bell",
};

export interface BannerProps {
  tone?: Exclude<Tone, "premium" | "neutral" | "ink">;
  title?: React.ReactNode;
  children?: React.ReactNode;
  /** Nút hành động ("Thử lại", "Xóa lọc"). Lỗi cần hành động thì bắt buộc có. */
  action?: React.ReactNode;
  onDismiss?: () => void;
  className?: string;
}

/**
 * Banner / thông báo inline (design system · Toast): nền *-tint, viền trái 4px *-text, icon + chữ.
 * Chữ lấy nguyên văn từ bảng MSG. role="alert" cho warning/danger, "status" cho còn lại.
 */
export function Banner({
  tone = "info",
  title,
  children,
  action,
  onDismiss,
  className,
}: BannerProps) {
  const urgent = tone === "warning" || tone === "danger";
  return (
    <div
      role={urgent ? "alert" : "status"}
      className={[styles.banner, styles[tone], className ?? ""].join(" ")}
    >
      <span className={styles.icon}>
        <Icon name={ICON[tone]} size={20} />
      </span>
      <div className={styles.text}>
        {title && <strong className={styles.title}>{title}</strong>}
        {children && <span>{children}</span>}
      </div>
      {action && <div className={styles.action}>{action}</div>}
      {onDismiss && (
        <button
          type="button"
          className={styles.close}
          onClick={onDismiss}
          aria-label="Đóng thông báo"
        >
          <Icon name="close" size={20} />
        </button>
      )}
    </div>
  );
}
