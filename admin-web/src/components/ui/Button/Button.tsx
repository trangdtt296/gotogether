import type { ButtonHTMLAttributes } from "react";
import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import { Spinner } from "@/components/ui/Spinner/Spinner";
import styles from "./Button.module.css";

export type ButtonVariant = "primary" | "secondary" | "ghost" | "destructive";

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  /** md = 40px (mặc định admin) · sm = 32px (trong ô bảng, phân trang). */
  size?: "md" | "sm";
  block?: boolean;
  loading?: boolean;
  icon?: IconName;
  /** Nút chỉ có icon: bắt buộc `aria-label` (nên kèm Tooltip). */
  iconOnly?: boolean;
}

/**
 * Nút Web admin (design system · AdminControls): cao 40 / 32, bo radius-sm.
 * Primary nền action-strong (chữ 14px cần ≥ 4,5:1). Destructive = viền đỏ trên nền trắng; hành động
 * thật vẫn qua ConfirmDialog. Loading giữ nguyên bề rộng và chặn bấm lặp.
 */
export function Button({
  variant = "primary",
  size = "md",
  block,
  loading,
  icon,
  iconOnly,
  disabled,
  className,
  children,
  type = "button",
  ...rest
}: ButtonProps) {
  const cls = [
    styles.btn,
    styles[variant],
    styles[size],
    block ? styles.block : "",
    iconOnly ? styles.iconOnly : "",
    loading ? styles.loading : "",
    className ?? "",
  ]
    .filter(Boolean)
    .join(" ");
  return (
    <button
      type={type}
      className={cls}
      disabled={disabled || loading}
      aria-busy={loading || undefined}
      {...rest}
    >
      <span className={styles.content}>
        {icon && <Icon name={icon} size={20} />}
        {!iconOnly && children}
      </span>
      {loading && (
        <span className={styles.spinner}>
          <Spinner size={16} />
        </span>
      )}
    </button>
  );
}
