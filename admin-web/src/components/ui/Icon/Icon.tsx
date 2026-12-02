import { ICON_SHAPES, type IconName } from "./icons.generated";

export type { IconName } from "./icons.generated";

export interface IconProps {
  name: IconName;
  /** 20 (chip, badge, ô bảng) · 24 (mặc định) · 32 (trạng thái trống). Không phóng icon 24 lên 40. */
  size?: 16 | 20 | 24 | 32;
  /** Có nhãn = icon mang nghĩa (trình đọc màn hình đọc); không có = trang trí. */
  label?: string;
  className?: string;
}

/**
 * Icon của bộ GoTogether (lưới 24×24, nét 2px, đầu bo tròn), sinh từ contracts/design/icons.
 * Màu theo `currentColor` – đặt `color` bằng token ở phần tử cha.
 */
export function Icon({ name, size = 24, label, className }: IconProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      className={className}
      role={label ? "img" : undefined}
      aria-label={label}
      aria-hidden={label ? undefined : true}
      focusable="false"
    >
      {ICON_SHAPES[name]}
    </svg>
  );
}
