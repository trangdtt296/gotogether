"use client";

import { AccountMenu } from "@/features/auth/components/AccountMenu";
import { ROLE_LABEL } from "@/lib/auth/permissions";
import { useSession } from "@/lib/auth/session-context";
import styles from "./Sidebar.module.css";

/** Chữ viết tắt trên avatar: 2 chữ đầu của tên hiển thị, không có thì của phần trước `@` email. */
export function initialsOf(name: string): string {
  const local = name.split("@")[0] ?? "";
  const words = local
    .trim()
    .split(/[\s._-]+/)
    .filter(Boolean);
  const letters = words.length > 1 ? words[0]![0]! + words[1]![0]! : (words[0] ?? "").slice(0, 2);
  return letters.toUpperCase();
}

/**
 * Tài khoản của phiên ở đáy menu: avatar, tên / vai trò, email; bấm vào mở menu "Đổi mật khẩu" /
 * "Đăng xuất" (ADM-01 A3).
 */
export function SidebarUser() {
  const { email, role, displayName } = useSession();
  return (
    <div className={styles.user}>
      <AccountMenu label={`Tài khoản ${email}`}>
        <span className={styles.avatar} aria-hidden>
          {initialsOf(displayName ?? email)}
        </span>
        <span className={styles.userText}>
          <span className={styles.userName}>{displayName ?? ROLE_LABEL[role]}</span>
          <span className={styles.userEmail}>{email}</span>
        </span>
      </AccountMenu>
    </div>
  );
}
