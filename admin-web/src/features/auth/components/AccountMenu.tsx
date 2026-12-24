"use client";

import { DropdownMenu } from "radix-ui";
import { useState } from "react";
import { Icon } from "@/components/ui";
import { logout } from "@/features/auth/api";
import { ChangePasswordDialog } from "./ChangePasswordDialog";
import { DesignDialog } from "./DesignDialog";
import { ProfileDialog } from "./ProfileDialog";
import styles from "./AccountMenu.module.css";

/**
 * Menu tài khoản góc trên phải (ADM-01 A3, A4): "Hồ sơ", "Đổi mật khẩu",
 * "Giao diện" (A5), "Đăng xuất". `children` là nút mở
 * menu (email + avatar của phiên).
 */
export function AccountMenu({ children, label }: { children: React.ReactNode; label: string }) {
  const [changing, setChanging] = useState(false);
  const [viewing, setViewing] = useState(false);
  const [theming, setTheming] = useState(false);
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
            <DropdownMenu.Item className={styles.item} onSelect={() => setViewing(true)}>
              <Icon name="profile" size={20} />
              Hồ sơ
            </DropdownMenu.Item>
            <DropdownMenu.Item className={styles.item} onSelect={() => setChanging(true)}>
              <Icon name="lock" size={20} />
              Đổi mật khẩu
            </DropdownMenu.Item>
            <DropdownMenu.Item className={styles.item} onSelect={() => setTheming(true)}>
              <Icon name="image" size={20} />
              Giao diện
            </DropdownMenu.Item>
            <DropdownMenu.Separator className={styles.separator} />
            <DropdownMenu.Item className={styles.item} onSelect={() => void signOut()}>
              <Icon name="close" size={20} />
              Đăng xuất
            </DropdownMenu.Item>
          </DropdownMenu.Content>
        </DropdownMenu.Portal>
      </DropdownMenu.Root>
      {viewing && <ProfileDialog onClose={() => setViewing(false)} />}
      {changing && <ChangePasswordDialog onClose={() => setChanging(false)} />}
      {theming && <DesignDialog onClose={() => setTheming(false)} />}
    </>
  );
}
