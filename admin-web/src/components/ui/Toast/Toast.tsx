"use client";

import { createContext, useCallback, useContext, useMemo, useState } from "react";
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

const ToastContext = createContext<((t: ToastOptions) => void) | null>(null);

/** Gọi `toast({ title, tone })` để hiện snackbar tự tắt sau 4 giây (xếp hàng, không chồng). */
export function useToast() {
  const show = useContext(ToastContext);
  if (!show) throw new Error("useToast cần <ToastProvider> (đã đặt trong app/providers.tsx)");
  return show;
}

/** Vùng hiện toast góc dưới phải; chữ lấy nguyên văn từ bảng MSG. */
export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [items, setItems] = useState<ToastItem[]>([]);
  const show = useCallback(
    (t: ToastOptions) => setItems((list) => [...list, { ...t, id: Date.now() + Math.random() }]),
    [],
  );
  const remove = (id: number) => setItems((list) => list.filter((t) => t.id !== id));
  const value = useMemo(() => show, [show]);

  return (
    <ToastContext.Provider value={value}>
      <RadixToast.Provider duration={4000} label="Thông báo">
        {children}
        {items.map(({ id, tone = "success", title, description, action }) => (
          <RadixToast.Root
            key={id}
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
    </ToastContext.Provider>
  );
}
