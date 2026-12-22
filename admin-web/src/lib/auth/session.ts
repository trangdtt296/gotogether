import { cookies, headers } from "next/headers";
import { redirect } from "next/navigation";
import { cache } from "react";
import type { Schema } from "@/lib/api/client";
import { ADMIN_ROLES, type AdminRole, canSeeScreen } from "@/lib/auth/permissions";
import {
  ADMIN_TOKEN_COOKIE,
  isAuthBypassed,
  PATHNAME_HEADER,
  safeNextPath,
} from "@/lib/auth/session-config";
import type { AdminSession } from "@/lib/auth/session-context";
import { backendFetch } from "@/lib/bff/backend";
import { DEFAULT_SCREEN_HREF } from "@/lib/navigation";

/**
 * Đọc phiên quản trị ở server (Server Component / Route Handler). Gọi nhiều lần trong một lần
 * render chỉ tính một lần (`cache`).
 *
 * - Dev bỏ qua đăng nhập (`AUTH_BYPASS=true`): phiên giả, vai trò lấy từ `AUTH_BYPASS_ROLE`
 *   (mặc định `ADMIN`) để thử menu / quyền của từng vai trò.
 * - Còn lại: đọc cookie phiên HttpOnly, hỏi backend tài khoản đang đăng nhập (`GET /admin/me`).
 *   Phiên hết hạn (8 giờ / 30 phút không thao tác, ADM-01 BR-05) hoặc không gọi được backend thì
 *   trả `null` (về trang đăng nhập).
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
  try {
    const res = await backendFetch("/admin/me", { token });
    if (!res.ok) return null;
    const me = (await res.json()) as Schema<"AdminMeResponse">;
    return { email: me.email, displayName: me.fullName, role: me.role };
  } catch {
    return null;
  }
});

/** Phiên bắt buộc: chưa đăng nhập / hết phiên thì về ADM-01, đăng nhập xong quay lại trang đang mở. */
export async function requireSession(): Promise<AdminSession> {
  const session = await getAdminSession();
  if (!session) {
    const next = safeNextPath((await headers()).get(PATHNAME_HEADER));
    redirect(next ? `/login?next=${encodeURIComponent(next)}` : "/login");
  }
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
