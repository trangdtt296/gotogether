"use client";

import { Badge } from "@/components/ui";
import { AccountMenu } from "@/features/auth/components/AccountMenu";
import { ROLE_LABEL } from "@/lib/auth/permissions";
import { useSession } from "@/lib/auth/session-context";
import { isDev } from "@/lib/env";
import styles from "./Topbar.module.css";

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
 * Thanh trên (cao 56): nhãn môi trường, vai trò, tài khoản của phiên đang đăng nhập; bấm vào tài
 * khoản mở menu "Đổi mật khẩu" / "Đăng xuất" (ADM-01 A3).
 */
export function Topbar() {
  const { email, role, displayName } = useSession();
  return (
    <header className={styles.topbar}>
      {isDev && (
        <Badge tone="warning" solid icon="settings">
          DEV
        </Badge>
      )}
      <div className={styles.user}>
        <Badge tone="neutral" icon="profile">
          {ROLE_LABEL[role]}
        </Badge>
        <AccountMenu label={`Tài khoản ${email}`}>
          <span>{email}</span>
          <span className={styles.avatar} aria-hidden>
            {initialsOf(displayName ?? email)}
          </span>
        </AccountMenu>
      </div>
    </header>
  );
}
