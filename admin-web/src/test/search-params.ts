import { useMemo, useSyncExternalStore } from "react";

/**
 * Thay `useSearchParams` trong test: đọc thanh địa chỉ của jsdom và dựng lại khi màn gọi
 * `history.replaceState` / `pushState`, giống Next.js. Đặt URL trước khi render bằng `openUrl`.
 */
const listeners = new Set<() => void>();
const original = window.history.replaceState.bind(window.history);
window.history.replaceState = (...args) => {
  original(...args);
  listeners.forEach((notify) => notify());
};

const originalPush = window.history.pushState.bind(window.history);
window.history.pushState = (...args) => {
  originalPush(...args);
  listeners.forEach((notify) => notify());
};

const subscribe = (notify: () => void) => {
  listeners.add(notify);
  return () => listeners.delete(notify);
};

export function useTestSearchParams(): URLSearchParams {
  const search = useSyncExternalStore(subscribe, () => window.location.search);
  return useMemo(() => new URLSearchParams(search), [search]);
}

export const openUrl = (url: string) => original(null, "", url);
