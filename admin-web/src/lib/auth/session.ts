import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { cache } from "react";
import { ADMIN_ROLES, type AdminRole, canSeeScreen } from "@/lib/auth/permissions";
import { ADMIN_TOKEN_COOKIE, isAuthBypassed } from "@/lib/auth/session-config";
import type { AdminSession } from "@/lib/auth/session-context";
import { DEFAULT_SCREEN_HREF } from "@/lib/navigation";

/**
 * Đọc phiên quản trị ở server (Server Component / Route Handler). Gọi nhiều lần trong một lần
 * render chỉ tính một lần (`cache`).
 *
 * - Dev bỏ qua đăng nhập (`AUTH_BYPASS=true`): phiên giả, vai trò lấy từ `AUTH_BYPASS_ROLE`
 *   (mặc định `ADMIN`) để thử menu / quyền của từng vai trò.
 * - KAN-32 (ADM-01): đọc cookie phiên HttpOnly và hỏi backend thông tin tài khoản (mô hình BFF).
 *   Chưa có API nên hiện trả `null` (về trang đăng nhập).
 */
export const getAdminSession = cache(async (): Promise<AdminSession | null> => {
  // Đọc cookie trước tiên: trang dùng phiên luôn render theo từng request, không bị dựng tĩnh lúc build
  const token = (await cookies()).get(ADMIN_TOKEN_COOKIE)?.value;
  if (isAuthBypassed()) {
    const role = process.env.AUTH_BYPASS_ROLE as AdminRole | undefined;
    return {
      email: "dev@localhost",
      displayName: "Dev",
      role: role && ADMIN_ROLES.includes(role) ? role : "ADMIN",
    };
  }
  if (!token) return null;
  // TODO KAN-32: gửi token lên API thông tin tài khoản quản trị, trả email / vai trò.
  return null;
});

/** Phiên bắt buộc: chưa đăng nhập thì về ADM-01. */
export async function requireSession(): Promise<AdminSession> {
  const session = await getAdminSession();
  if (!session) redirect("/login");
  return session;
}

/**
 * Đầu mỗi `page.tsx` thuộc `(admin)`: `await requireScreen("ADM-16")`. Vai trò không được xem màn
 * này (gõ thẳng URL, link cũ) thì chuyển về màn mặc định của vai trò (ADM-01 BR-06).
 */
export async function requireScreen(code: string): Promise<AdminSession> {
  const session = await requireSession();
  if (!canSeeScreen(session.role, code)) redirect(DEFAULT_SCREEN_HREF[session.role]);
  return session;
}
