"use client";

import { useState, useSyncExternalStore } from "react";
import { Sidebar } from "@/components/layout/Sidebar/Sidebar";
import { TopBar } from "@/components/layout/TopBar/TopBar";
import styles from "./AdminShell.module.css";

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

/** Khung chung Web admin: menu trái + thanh trên cùng + nội dung. */
export function AdminShell({ children }: { children: React.ReactNode }) {
  const narrow = useNarrowWindow();
  // Chưa bấm nút thu gọn thì theo bề rộng cửa sổ
  const [choice, setChoice] = useState<boolean>();
  const collapsed = choice ?? narrow;
  return (
    <div className={styles.shell}>
      <Sidebar collapsed={collapsed} />
      <div className={styles.main}>
        <TopBar menuCollapsed={collapsed} onToggleMenu={() => setChoice(!collapsed)} />
        <main className={styles.content}>{children}</main>
      </div>
    </div>
  );
}
