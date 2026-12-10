import Link from "next/link";
import { Icon } from "@/components/ui";
import type { MenuGroup, MenuItem } from "@/lib/navigation";
import styles from "./Sidebar.module.css";

function Item({ item, pathname }: { item: MenuItem; pathname: string }) {
  const active = pathname === item.href || pathname.startsWith(`${item.href}/`);
  return (
    <Link
      href={item.href}
      className={[styles.item, active ? styles.active : ""].join(" ")}
      aria-current={active ? "page" : undefined}
      title={item.label}
    >
      <Icon name={item.icon} size={20} />
      <span className={styles.itemLabel}>{item.label}</span>
    </Link>
  );
}

/** Một nhóm menu: bấm tiêu đề để thu gọn / mở; nhóm `flat` là một mục đứng riêng. */
export function SidebarGroup({
  group,
  pathname,
  open,
  onToggle,
}: {
  group: MenuGroup;
  pathname: string;
  open: boolean;
  onToggle: () => void;
}) {
  if (group.flat) {
    return (
      <div className={styles.group}>
        {group.items.map((item) => (
          <Item key={item.code} item={{ ...item, label: group.label }} pathname={pathname} />
        ))}
      </div>
    );
  }
  return (
    <div className={styles.group}>
      <button type="button" className={styles.groupLabel} aria-expanded={open} onClick={onToggle}>
        {group.label}
        <Icon name="chevron-right" size={16} className={styles.chevron} />
      </button>
      {open && (
        <div className={styles.groupItems}>
          {group.items.map((item) => (
            <Item key={item.code} item={item} pathname={pathname} />
          ))}
        </div>
      )}
    </div>
  );
}
