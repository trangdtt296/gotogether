"use client";

import { Tooltip as RadixTooltip } from "radix-ui";
import styles from "./Tooltip.module.css";

/**
 * Tooltip nền surface-inverse (design system · KpiTile, DataTable): dùng cho icon-button trong bảng,
 * chữ bị cắt, lý do nút bị khóa. Không đặt thông tin duy nhất chỉ trong tooltip.
 * Cần `TooltipProvider` ở gốc (đã đặt trong app/providers.tsx).
 */
export function Tooltip({
  content,
  children,
}: {
  content: React.ReactNode;
  children: React.ReactElement;
}) {
  return (
    <RadixTooltip.Root>
      <RadixTooltip.Trigger asChild>{children}</RadixTooltip.Trigger>
      <RadixTooltip.Portal>
        <RadixTooltip.Content className={styles.tooltip} sideOffset={6}>
          {content}
          <RadixTooltip.Arrow className={styles.arrow} />
        </RadixTooltip.Content>
      </RadixTooltip.Portal>
    </RadixTooltip.Root>
  );
}

export const TooltipProvider = RadixTooltip.Provider;
