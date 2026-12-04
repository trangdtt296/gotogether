"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Icon, Logo } from "@/components/ui";
import { useSession } from "@/lib/auth/session-context";
import { menuForRole } from "@/lib/navigation";
import styles from "./Sidebar.module.css";

/**
 * Menu trái Web admin (design system · SidebarNav): rộng 232, nền tối (vùng data-theme="dark"),
 * 5 nhóm theo tài liệu. Mục đang mở: nền action-strong + thanh 3px bên trái + aria-current.
 * Mục "phát triển sau" (QĐ-65; nhà tài trợ / voucher: 04/12/2026) hiện mờ kèm icon clock, không bấm
 * được (chưa có trang); tên mục không bao giờ bị cắt.
 * Chỉ hiện các màn vai trò của phiên được xem (`menuForRole`).
 */
export function Sidebar() {
  const pathname = usePathname();
  const menu = menuForRole(useSession().role);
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
              const title = `${item.code} · ${item.label}`;
              if (item.deferred) {
                return (
                  <span
                    key={item.code}
                    className={[styles.item, styles.deferred].join(" ")}
                    aria-disabled="true"
                    title={title}
                  >
                    <span className={styles.itemLabel}>{item.label}</span>
                    <span className={styles.mark}>
                      <Icon name="clock" size={16} label="Phát triển sau" />
                    </span>
                  </span>
                );
              }
              const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
              return (
                <Link
                  key={item.code}
                  href={item.href}
                  className={[styles.item, active ? styles.active : ""].join(" ")}
                  aria-current={active ? "page" : undefined}
                  title={title}
                >
                  <span className={styles.itemLabel}>{item.label}</span>
                </Link>
              );
            })}
          </div>
        ))}
      </div>
      {hasDeferred && (
        <p className={styles.legend}>
          <Icon name="clock" size={16} /> Phát triển sau
        </p>
      )}
    </nav>
  );
}
