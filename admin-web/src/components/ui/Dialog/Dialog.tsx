"use client";

import { Dialog as RadixDialog } from "radix-ui";
import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import type { Tone } from "@/components/ui/Badge/Badge";
import styles from "./Dialog.module.css";

export interface DialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: React.ReactNode;
  /** Nút hành động (vd Hủy / Xác nhận), canh phải. */
  actions: React.ReactNode;
  children?: React.ReactNode;
  /** sm 480 · md 600 · lg 720 (design system: modal admin 480–720). */
  size?: "sm" | "md" | "lg";
  /** Icon tròn đầu hộp thoại theo tông (vd cảnh báo phá hủy). */
  icon?: IconName;
  tone?: Tone;
  /** false = bấm nền mờ / Esc không đóng (hành động phá hủy). */
  dismissible?: boolean;
}

/**
 * Hộp thoại dùng chung (popup MSG, xác nhận). Radix lo hành vi: khóa cuộn, giữ focus trong hộp
 * thoại, Esc để đóng, trả focus về nơi mở; giao diện lấy từ token.
 */
export function Dialog({
  open,
  onOpenChange,
  title,
  description,
  actions,
  children,
  size = "sm",
  icon,
  tone = "info",
  dismissible = true,
}: DialogProps) {
  const block = (e: Event) => {
    if (!dismissible) e.preventDefault();
  };
  return (
    <RadixDialog.Root open={open} onOpenChange={onOpenChange}>
      <RadixDialog.Portal>
        <RadixDialog.Overlay className={styles.overlay} />
        <RadixDialog.Content
          className={[styles.content, styles[size]].join(" ")}
          onPointerDownOutside={block}
          onEscapeKeyDown={block}
        >
          <div className={styles.head}>
            {icon && (
              <span className={[styles.icon, styles[tone]].join(" ")}>
                <Icon name={icon} size={24} />
              </span>
            )}
            <div className={styles.headText}>
              <RadixDialog.Title className={styles.title}>{title}</RadixDialog.Title>
              {description ? (
                <RadixDialog.Description className={styles.description}>
                  {description}
                </RadixDialog.Description>
              ) : (
                <RadixDialog.Description className="sr-only">{title}</RadixDialog.Description>
              )}
            </div>
          </div>
          {children && <div className={styles.body}>{children}</div>}
          <div className={styles.actions}>{actions}</div>
        </RadixDialog.Content>
      </RadixDialog.Portal>
    </RadixDialog.Root>
  );
}
