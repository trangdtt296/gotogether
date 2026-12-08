import { useEffect, useRef } from "react";
import { Icon } from "@/components/ui";
import styles from "./Sidebar.module.css";

/** Ô tìm mục menu; phím tắt ⌘K / Ctrl+K đưa con trỏ vào ô, Esc xóa. */
export function SidebarSearch({
  value,
  onChange,
}: {
  value: string;
  onChange: (value: string) => void;
}) {
  const inputRef = useRef<HTMLInputElement>(null);
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        inputRef.current?.focus();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);
  return (
    <div className={styles.search}>
      <Icon name="search" size={16} />
      <input
        ref={inputRef}
        type="search"
        placeholder="Tìm trong menu"
        aria-label="Tìm trong menu"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        onKeyDown={(e) => e.key === "Escape" && onChange("")}
      />
      <kbd aria-hidden>⌘K</kbd>
    </div>
  );
}
