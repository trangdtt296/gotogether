"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Breadcrumbs } from "@/components/layout/Breadcrumbs/Breadcrumbs";
import { Icon } from "@/components/ui";
import { useSession } from "@/lib/auth/session-context";
import { menuForRole, NOTIFICATION_SCREEN } from "@/lib/navigation";
import { TopBarUser } from "./TopBarUser";
import styles from "./TopBar.module.css";

/**
 * Thanh trên cùng: đường dẫn bên trái; chuông Thông báo (ADM-21, chỉ vai trò được xem) và tài khoản
 * bên phải.
 */
export function TopBar() {
  const pathname = usePathname();
  const notifications = menuForRole(useSession().role)
    .flatMap((group) => group.items)
    .find((item) => item.code === NOTIFICATION_SCREEN);
  return (
    <header className={styles.bar}>
      <Breadcrumbs />
      <div className={styles.actions}>
        {notifications && (
          <Link
            href={notifications.href}
            className={styles.bell}
            aria-label={notifications.label}
            title={notifications.label}
            aria-current={pathname.startsWith(notifications.href) ? "page" : undefined}
          >
            <Icon name="bell" size={20} />
          </Link>
        )}
        <TopBarUser />
      </div>
    </header>
  );
}
