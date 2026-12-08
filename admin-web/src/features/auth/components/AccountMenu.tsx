"use client";

import { DropdownMenu } from "radix-ui";
import { useState } from "react";
import { Icon } from "@/components/ui";
import { logout } from "@/features/auth/api";
import { ChangePasswordDialog } from "./ChangePasswordDialog";
import styles from "./AccountMenu.module.css";

/**
 * Menu tài khoản ở đáy menu trái (ADM-01 A3): "Đổi mật khẩu", "Đăng xuất". `children` là nút mở
 * menu (email + avatar của phiên).
 */
export function AccountMenu({ children, label }: { children: React.ReactNode; label: string }) {
  const [changing, setChanging] = useState(false);
  const [leaving, setLeaving] = useState(false);

  const signOut = async () => {
    setLeaving(true);
    try {
      await logout();
    } catch {
      // Lỗi mạng: cookie vẫn có thể còn; về trang đăng nhập, phiên tự hết hạn (BR-05)
    }
    // Cố ý tải lại toàn trang (không dùng router.push) để xóa sạch cache và state của phiên cũ
    // eslint-disable-next-line @next/next/no-location-assign-relative-destination
    window.location.assign("/login");
  };

  return (
    <>
      <DropdownMenu.Root>
        <DropdownMenu.Trigger className={styles.trigger} aria-label={label} disabled={leaving}>
          {children}
          <Icon name="chevron-right" size={16} className={styles.chevron} />
        </DropdownMenu.Trigger>
        <DropdownMenu.Portal>
          <DropdownMenu.Content className={styles.content} align="end" sideOffset={6}>
            <DropdownMenu.Item className={styles.item} onSelect={() => setChanging(true)}>
              <Icon name="lock" size={20} />
              Đổi mật khẩu
            </DropdownMenu.Item>
            <DropdownMenu.Separator className={styles.separator} />
            <DropdownMenu.Item className={styles.item} onSelect={() => void signOut()}>
              <Icon name="close" size={20} />
              Đăng xuất
            </DropdownMenu.Item>
          </DropdownMenu.Content>
        </DropdownMenu.Portal>
      </DropdownMenu.Root>
      {changing && <ChangePasswordDialog onClose={() => setChanging(false)} />}
    </>
  );
}
