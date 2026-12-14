"use client";

import { useSyncExternalStore } from "react";
import { Toast as RadixToast } from "radix-ui";
import { Icon, type IconName } from "@/components/ui/Icon/Icon";
import styles from "./Toast.module.css";

type ToastTone = "success" | "info" | "warning" | "danger";

export interface ToastOptions {
  tone?: ToastTone;
  title: string;
  description?: string;
  /** Tối đa 1 hành động, vd "Hoàn tác". */
  action?: { label: string; onClick: () => void };
  /** Cùng khóa thì thay toast cũ, không xếp thêm (vd mất kết nối báo từ nhiều request). */
  key?: string;
  /** Mặc định 4 giây; `Infinity` là chờ người dùng đóng. */
  duration?: number;
}

interface ToastItem extends ToastOptions {
  id: number;
}

const ICON: Record<ToastTone, IconName> = {
  success: "check",
  info: "bell",
  warning: "warning",
  danger: "warning",
};

// Danh sách toast dùng chung cả app: gọi được ngoài component (vd lỗi chung trong QueryClient).
let items: ToastItem[] = [];
let nextId = 0;
const listeners = new Set<() => void>();

function setItems(next: ToastItem[]) {
  items = next;
  listeners.forEach((l) => l());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

const EMPTY: ToastItem[] = [];

/**
 * Hiện snackbar góc dưới phải, tự tắt sau 4 giây (xếp hàng, không chồng); chữ lấy nguyên văn từ
 * bảng MSG. Gọi được ở bất kỳ đâu, không cần hook; cần `<ToastProvider>` (đặt ở app/providers.tsx).
 */
export function toast(options: ToastOptions) {
  const others = options.key ? items.filter((t) => t.key !== options.key) : items;
  setItems([...others, { ...options, id: nextId++ }]);
}

/** Ẩn toast theo khóa, vd đã kết nối lại. */
export function dismissToast(key: string) {
  setItems(items.filter((t) => t.key !== key));
}

/** Ẩn mọi toast (test, đăng xuất). */
export function clearToasts() {
  setItems([]);
}

/** Giữ để dùng trong component cho quen tay: `const toast = useToast(); toast({ title })`. */
export function useToast() {
  return toast;
}

/** Vùng hiện toast góc dưới phải. */
export function ToastProvider({ children }: { children: React.ReactNode }) {
  const list = useSyncExternalStore(
    subscribe,
    () => items,
    () => EMPTY,
  );
  const remove = (id: number) => setItems(items.filter((t) => t.id !== id));

  return (
    <RadixToast.Provider duration={4000} label="Thông báo">
      {children}
      {list.map(({ id, tone = "success", title, description, action, duration }) => (
        <RadixToast.Root
          key={id}
          duration={duration}
          className={[styles.toast, styles[tone]].join(" ")}
          type={tone === "warning" || tone === "danger" ? "foreground" : "background"}
          onOpenChange={(open) => !open && remove(id)}
        >
          <span className={styles.icon}>
            <Icon name={ICON[tone]} size={20} />
          </span>
          <div className={styles.text}>
            <RadixToast.Title className={styles.title}>{title}</RadixToast.Title>
            {description && <RadixToast.Description>{description}</RadixToast.Description>}
          </div>
          {action && (
            <RadixToast.Action
              altText={action.label}
              className={styles.action}
              onClick={action.onClick}
            >
              {action.label}
            </RadixToast.Action>
          )}
          <RadixToast.Close className={styles.close} aria-label="Đóng thông báo">
            <Icon name="close" size={16} />
          </RadixToast.Close>
        </RadixToast.Root>
      ))}
      <RadixToast.Viewport className={styles.viewport} />
    </RadixToast.Provider>
  );
}
