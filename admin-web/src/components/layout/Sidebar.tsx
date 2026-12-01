"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { ADMIN_MENU, menuForRole, type AdminRole } from "@/lib/auth/permissions";
import styles from "./Sidebar.module.css";

/** `role`: vai trò của admin đang đăng nhập (truyền vào từ KAN-32); chưa có thì hiện đủ menu. */
export function Sidebar({ role }: { role?: AdminRole }) {
  const pathname = usePathname();
  const menu = role ? menuForRole(role) : ADMIN_MENU;
  return (
    <nav className={styles.sidebar} aria-label="Menu quản trị">
      <div className={styles.logo}>
        <b>G</b>GoTogether Admin
      </div>
      {menu.map((group) => (
        <div key={group.label}>
          <div className={styles.group}>{group.label}</div>
          {group.items.map((item) => {
            const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
            return (
              <Link
                key={item.code}
                href={item.href}
                className={active ? `${styles.item} ${styles.active}` : styles.item}
                title={item.code}
              >
                {item.label}
                {item.deferred && <span className={styles.later}>Sau</span>}
              </Link>
            );
          })}
        </div>
      ))}
    </nav>
  );
}
