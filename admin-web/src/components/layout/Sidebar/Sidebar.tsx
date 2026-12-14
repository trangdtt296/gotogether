"use client";

import { usePathname } from "next/navigation";
import { useState, useSyncExternalStore } from "react";
import { Icon, Logo } from "@/components/ui";
import { useSession } from "@/lib/auth/session-context";
import { menuForRole, NOTIFICATION_SCREEN } from "@/lib/navigation";
import { SidebarGroup } from "./SidebarGroup";
import styles from "./Sidebar.module.css";

/** Cửa sổ hẹp thì menu tự thu gọn để nhường chỗ cho nội dung. */
const NARROW = "(max-width: 1100px)";

function useNarrowWindow() {
  return useSyncExternalStore(
    (onChange) => {
      const query = window.matchMedia?.(NARROW);
      query?.addEventListener("change", onChange);
      return () => query?.removeEventListener("change", onChange);
    },
    () => window.matchMedia?.(NARROW).matches ?? false,
    () => false,
  );
}

/**
 * Menu trái Web admin: logo + nút thu gọn, "Tổng quan" đứng riêng, các nhóm thu gọn được (mục con
 * thụt vào có đường kẻ dẫn). Tài khoản và Thông báo nằm ở thanh trên cùng. Mục đang mở: nền cam đặc + aria-current. Mục "phát triển sau" mở trang giữ chỗ. Chỉ
 * hiện các màn vai trò của phiên được xem (`menuForRole`).
 */
export function Sidebar() {
  const pathname = usePathname();
  const menu = menuForRole(useSession().role)
    .map((group) => ({
      ...group,
      items: group.items.filter((item) => item.code !== NOTIFICATION_SCREEN),
    }))
    .filter((group) => group.items.length > 0);
  const narrow = useNarrowWindow();
  // Chưa bấm nút thu gọn thì theo bề rộng cửa sổ
  const [choice, setCollapsed] = useState<boolean>();
  const collapsed = choice ?? narrow;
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
        <Logo size={28} suffix="Admin" tone="dark" showWordmark={!collapsed} />
        <button
          type="button"
          className={styles.collapseButton}
          aria-label={collapsed ? "Mở rộng menu" : "Thu gọn menu"}
          aria-expanded={!collapsed}
          onClick={() => setCollapsed(!collapsed)}
        >
          <Icon name={collapsed ? "chevrons-right" : "chevrons-left"} size={16} />
        </button>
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
