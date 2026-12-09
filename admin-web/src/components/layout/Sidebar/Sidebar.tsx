"use client";

import { usePathname } from "next/navigation";
import { useState, useSyncExternalStore } from "react";
import { Icon, Logo } from "@/components/ui";
import { useSession } from "@/lib/auth/session-context";
import { menuForRole, searchMenu } from "@/lib/navigation";
import { SidebarGroup } from "./SidebarGroup";
import { SidebarSearch } from "./SidebarSearch";
import { SidebarUser } from "./SidebarUser";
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
 * Menu trái Web admin: logo + nút thu gọn, ô tìm mục menu (⌘K / Ctrl+K), 5 nhóm thu gọn được, tài
 * khoản ở đáy. Mục đang mở: nền cam đặc + aria-current. Mục "phát triển sau" mở trang giữ chỗ. Chỉ
 * hiện các màn vai trò của phiên được xem (`menuForRole`).
 */
export function Sidebar() {
  const pathname = usePathname();
  const menu = menuForRole(useSession().role);
  const narrow = useNarrowWindow();
  // Chưa bấm nút thu gọn thì theo bề rộng cửa sổ
  const [choice, setCollapsed] = useState<boolean>();
  const collapsed = choice ?? narrow;
  const [query, setQuery] = useState("");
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
        {!collapsed && <Logo size={28} suffix="Admin" />}
        <button
          type="button"
          className={styles.collapseButton}
          aria-label={collapsed ? "Mở rộng menu" : "Thu gọn menu"}
          aria-expanded={!collapsed}
          onClick={() => {
            setCollapsed(!collapsed);
            setQuery("");
          }}
        >
          <Icon name={collapsed ? "chevron-right" : "arrow-left"} size={16} />
        </button>
      </div>
      {!collapsed && <SidebarSearch value={query} onChange={setQuery} />}
      <div className={styles.groups}>
        {searchMenu(menu, query).map((group) => (
          <SidebarGroup
            key={group.label}
            group={group}
            pathname={pathname}
            // Đang tìm hoặc menu chỉ còn icon thì luôn mở
            open={collapsed || query !== "" || !closed.has(group.label)}
            onToggle={() => toggle(group.label)}
          />
        ))}
      </div>
      <SidebarUser />
    </nav>
  );
}
