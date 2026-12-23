"use client";

import { useSyncExternalStore } from "react";
import { STORAGE_KEY } from "./design-init-script";
import { DESIGNS } from "./designs.generated";

export type DesignId = (typeof DESIGNS)[number]["id"];

const DEFAULT: DesignId = DESIGNS[0].id;
const CHANGED = "gt-design-changed";

const current = (): DesignId =>
  DESIGNS.find((d) => d.id === document.documentElement.dataset.design)?.id ?? DEFAULT;

/** Đổi bộ giao diện ngay và nhớ trên trình duyệt này. */
export function setDesign(id: DesignId) {
  document.documentElement.dataset.design = id;
  try {
    localStorage.setItem(STORAGE_KEY, id);
  } catch {
    // Trình duyệt chặn lưu trữ: vẫn đổi, chỉ không nhớ cho lần sau
  }
  window.dispatchEvent(new Event(CHANGED));
}

const subscribe = (onChange: () => void) => {
  window.addEventListener(CHANGED, onChange);
  return () => window.removeEventListener(CHANGED, onChange);
};

export const useDesign = () => useSyncExternalStore(subscribe, current, () => DEFAULT);
