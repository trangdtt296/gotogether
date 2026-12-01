"use client";

import { Dialog as RadixDialog } from "radix-ui";
import styles from "./Dialog.module.css";

export interface DialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  /** Nút hành động (vd Hủy / Xác nhận) */
  actions: React.ReactNode;
  children?: React.ReactNode;
}

/**
 * Hộp thoại dùng chung (popup MSG, xác nhận). Radix lo phần hành vi: khóa cuộn, giữ tiêu điểm trong
 * hộp thoại, đóng bằng Esc, đọc được bằng trình đọc màn hình; giao diện lấy từ tokens.css.
 */
export function Dialog({ open, onOpenChange, title, description, actions, children }: DialogProps) {
  return (
    <RadixDialog.Root open={open} onOpenChange={onOpenChange}>
      <RadixDialog.Portal>
        <RadixDialog.Overlay className={styles.overlay} />
        <RadixDialog.Content className={styles.content}>
          <RadixDialog.Title className={styles.title}>{title}</RadixDialog.Title>
          {description ? (
            <RadixDialog.Description className={styles.description}>
              {description}
            </RadixDialog.Description>
          ) : null}
          {children}
          <div className={styles.actions}>{actions}</div>
        </RadixDialog.Content>
      </RadixDialog.Portal>
    </RadixDialog.Root>
  );
}
