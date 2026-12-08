"use client";

import { Tabs as RadixTabs } from "radix-ui";
import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import styles from "./Tabs.module.css";

export interface TabItem {
  id: string;
  label: string;
  icon: IconName;
  /** Hiện chấm báo tab có thay đổi chưa lưu. */
  changed?: boolean;
}

/**
 * Thanh tab: icon + nhãn, đường kẻ ngang ôm quanh tab đang chọn (chữ cam). Nội dung từng tab là
 * `<TabPanel value={id}>` đặt trong `children` (phím mũi tên chuyển tab – Radix lo hành vi).
 */
export function Tabs({
  items,
  label,
  value,
  onValueChange,
  children,
}: {
  items: TabItem[];
  /** Tên thanh tab cho trình đọc màn hình. */
  label: string;
  /** Truyền khi màn hình cần giữ tab đang chọn (vd trên URL); bỏ trống thì mở tab đầu. */
  value?: string;
  onValueChange?: (value: string) => void;
  children: React.ReactNode;
}) {
  return (
    <RadixTabs.Root
      value={value}
      defaultValue={value === undefined ? items[0]?.id : undefined}
      onValueChange={onValueChange}
    >
      <RadixTabs.List className={styles.list} aria-label={label}>
        {items.map((t) => (
          <RadixTabs.Trigger key={t.id} value={t.id} className={styles.tab}>
            <Icon name={t.icon} size={20} />
            {t.label}
            {t.changed && (
              <span className={styles.dot} role="img" aria-label="có thay đổi chưa lưu" />
            )}
          </RadixTabs.Trigger>
        ))}
      </RadixTabs.List>
      {children}
    </RadixTabs.Root>
  );
}

export const TabPanel = RadixTabs.Content;
