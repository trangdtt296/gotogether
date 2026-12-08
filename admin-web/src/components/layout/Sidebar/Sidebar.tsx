"use client";

import { usePathname } from "next/navigation";
import { useState } from "react";
import { Badge, Icon, Logo } from "@/components/ui";
import { useSession } from "@/lib/auth/session-context";
import { isDev } from "@/lib/env";
import { menuForRole, searchMenu } from "@/lib/navigation";
import { SidebarGroup } from "./SidebarGroup";
import { SidebarSearch } from "./SidebarSearch";
import { SidebarUser } from "./SidebarUser";
import styles from "./Sidebar.module.css";

/**
 * Menu trái Web admin: logo + nút thu gọn, ô tìm mục menu (⌘K / Ctrl+K), 5 nhóm thu gọn được, tài
 * khoản ở đáy. Mục đang mở: nền cam đặc + aria-current. Mục "phát triển sau" (QĐ-65; nhà tài trợ /
 * voucher: 04/12/2026) hiện mờ kèm icon clock, không bấm được. Chỉ hiện các màn vai trò của phiên
 * được xem (`menuForRole`).
 */
export function Sidebar() {
  const pathname = usePathname();
  const menu = menuForRole(useSession().role);
  const [collapsed, setCollapsed] = useState(false);
  const [query, setQuery] = useState("");
  const [closed, setClosed] = useState<ReadonlySet<string>>(new Set());
  const hasDeferred = menu.some((g) => g.items.some((i) => i.deferred));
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
      {(isDev || (hasDeferred && !collapsed)) && (
        <div className={styles.footnote}>
          {hasDeferred && !collapsed && (
            <p className={styles.legend}>
              <Icon name="clock" size={16} /> Phát triển sau
            </p>
          )}
          {isDev && (
            <Badge tone="warning" solid icon="settings">
              DEV
            </Badge>
          )}
        </div>
      )}
      <SidebarUser />
    </nav>
  );
}
