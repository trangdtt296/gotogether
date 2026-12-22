"use client";

import { Breadcrumbs } from "@/components/layout/Breadcrumbs/Breadcrumbs";
import { Icon } from "@/components/ui";
import { TopBarUser } from "./TopBarUser";
import styles from "./TopBar.module.css";

/** Thanh trên cùng: nút thu gọn menu và đường dẫn bên trái, tài khoản bên phải. */
export function TopBar({
  menuCollapsed,
  onToggleMenu,
}: {
  menuCollapsed: boolean;
  onToggleMenu: () => void;
}) {
  return (
    <header className={styles.bar}>
      <button
        type="button"
        className={styles.toggle}
        aria-label={menuCollapsed ? "Mở rộng menu" : "Thu gọn menu"}
        aria-expanded={!menuCollapsed}
        onClick={onToggleMenu}
      >
        <Icon name={menuCollapsed ? "chevrons-right" : "chevrons-left"} size={16} />
      </button>
      <Breadcrumbs />
      <div className={styles.actions}>
        <TopBarUser />
      </div>
    </header>
  );
}
