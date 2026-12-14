"use client";

import { usePathname } from "next/navigation";
import { useState } from "react";
import { Logo } from "@/components/ui";
import { useSession } from "@/lib/auth/session-context";
import { menuForRole, NOTIFICATION_SCREEN } from "@/lib/navigation";
import { SidebarGroup } from "./SidebarGroup";
import styles from "./Sidebar.module.css";

/**
 * Menu trái Web admin: logo (thu gọn bằng nút ở thanh trên cùng), "Tổng quan" đứng riêng, các nhóm thu gọn được (mục con
 * thụt vào có đường kẻ dẫn). Tài khoản và Thông báo nằm ở thanh trên cùng. Mục đang mở: nền cam đặc + aria-current. Mục "phát triển sau" mở trang giữ chỗ. Chỉ
 * hiện các màn vai trò của phiên được xem (`menuForRole`).
 */
export function Sidebar({ collapsed = false }: { collapsed?: boolean }) {
  const pathname = usePathname();
  const menu = menuForRole(useSession().role)
    .filter((group) => !group.hidden)
    .map((group) => ({
      ...group,
      items: group.items.filter((item) => item.code !== NOTIFICATION_SCREEN),
    }))
    .filter((group) => group.items.length > 0);
  const [closed, setClosed] = useState<ReadonlySet<string>>(new Set());
  const toggle = (label: string) => {
    const next = new Set(closed);
    if (!next.delete(label)) next.add(label);
    setClosed(next);
  };
  return (
    <nav
      className={[styles.sidebar, collapsed ? styles.collapsed : ""].join(" ")}
      aria-label="Menu quản trị"
    >
      <div className={styles.header}>
        <Logo size={44} textSize={16} suffix="Admin" tone="dark" showWordmark={!collapsed} />
      </div>
      <div className={styles.groups}>
        {menu.map((group) => (
          <SidebarGroup
            key={group.label}
            group={group}
            pathname={pathname}
            // Menu chỉ còn icon thì luôn mở
            open={collapsed || !closed.has(group.label)}
            onToggle={() => toggle(group.label)}
          />
        ))}
      </div>
    </nav>
  );
}
