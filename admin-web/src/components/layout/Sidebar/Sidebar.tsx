"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Icon, Logo } from "@/components/ui";
import { ADMIN_MENU, menuForRole, type AdminRole } from "@/lib/auth/permissions";
import styles from "./Sidebar.module.css";

/**
 * Menu trái Web admin (design system · SidebarNav): rộng 232, nền tối (vùng data-theme="dark"),
 * 5 nhóm theo tài liệu. Mục đang mở: nền action-strong + thanh 3px bên trái + aria-current.
 * Mục "phát triển sau" (QĐ-65) đánh dấu bằng icon clock; tên mục không bao giờ bị cắt.
 * `role`: vai trò admin đang đăng nhập (truyền vào từ KAN-32); chưa có thì hiện đủ menu.
 */
export function Sidebar({ role }: { role?: AdminRole }) {
  const pathname = usePathname();
  const menu = role ? menuForRole(role) : ADMIN_MENU;
  const hasDeferred = menu.some((g) => g.items.some((i) => i.deferred));
  return (
    <nav className={styles.sidebar} aria-label="Menu quản trị" data-theme="dark">
      <div className={styles.logo}>
        <Logo size={28} tone="dark" suffix="Admin" />
      </div>
      <div className={styles.groups}>
        {menu.map((group) => (
          <div key={group.label} className={styles.group}>
            <div className={styles.groupLabel}>{group.label}</div>
            {group.items.map((item) => {
              const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
              return (
                <Link
                  key={item.code}
                  href={item.href}
                  className={[styles.item, active ? styles.active : ""].join(" ")}
                  aria-current={active ? "page" : undefined}
                  title={`${item.code} · ${item.label}`}
                >
                  <span className={styles.itemLabel}>{item.label}</span>
                  {item.deferred && (
                    <span className={styles.mark}>
                      <Icon name="clock" size={16} label="Phát triển sau" />
                    </span>
                  )}
                </Link>
              );
            })}
          </div>
        ))}
      </div>
      {hasDeferred && (
        <p className={styles.legend}>
          <Icon name="clock" size={16} /> Phát triển sau (QĐ-65)
        </p>
      )}
    </nav>
  );
}
