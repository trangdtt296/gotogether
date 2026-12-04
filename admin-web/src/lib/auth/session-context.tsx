"use client";

import { createContext, useContext } from "react";
import { type AdminRole, hasPermission } from "@/lib/auth/permissions";

/** Phiên quản trị đang đăng nhập (đọc ở server trong `(admin)/layout.tsx`). */
export interface AdminSession {
  email: string;
  role: AdminRole;
  displayName?: string;
}

const SessionContext = createContext<AdminSession | null>(null);

/** Đặt một lần ở `(admin)/layout.tsx`; component con đọc bằng `useSession` / `useCan`. */
export function SessionProvider({
  session,
  children,
}: {
  session: AdminSession;
  children: React.ReactNode;
}) {
  return <SessionContext.Provider value={session}>{children}</SessionContext.Provider>;
}

/** Phiên hiện tại; chỉ dùng trong các trang thuộc `(admin)`. */
export function useSession(): AdminSession {
  const session = useContext(SessionContext);
  if (!session) throw new Error("useSession cần <SessionProvider> (đặt ở app/(admin)/layout.tsx)");
  return session;
}

/**
 * Vai trò hiện tại có quyền `permission` (vd `"ADM-16:LOCK"`) không: dùng để ẩn / khóa nút.
 * Chỉ để trải nghiệm tốt hơn, máy chủ luôn kiểm tra lại quyền.
 */
export function useCan(permission: string): boolean {
  return hasPermission(useSession().role, permission);
}
