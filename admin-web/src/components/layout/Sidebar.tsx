"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { ADMIN_MENU } from "@/lib/auth/permissions";
import styles from "./Sidebar.module.css";

export function Sidebar() {
  const pathname = usePathname();
  return (
    <nav className={styles.sidebar} aria-label="Menu quản trị">
      <div className={styles.logo}>
        <b>G</b>GoTogether Admin
      </div>
      {ADMIN_MENU.map((group) => (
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
