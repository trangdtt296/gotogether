import type { NextResponse } from "next/server";
import type { Schema } from "@/lib/api/client";
import { backendFetch } from "@/lib/bff/backend";
import { ADMIN_REFRESH_COOKIE, ADMIN_TOKEN_COOKIE, sessionCookieOptions } from "./session-config";

/** Đổi token trước khi hết hạn chừng này, tránh gửi token vừa hết hạn tới backend. */
const REFRESH_SKEW_MS = 60_000;

/** Máy chủ không trả lời thì thôi chờ, bằng thời gian đọc phiên (`SESSION_TIMEOUT_MS`). */
const REFRESH_TIMEOUT_MS = 10_000;

/** Giờ hết hạn (ms) trong claim `exp` của JWT; không đọc được thì `null`. Chỉ để lên lịch đổi token. */
export function tokenExpiryMs(token: string): number | null {
  const payload = token.split(".")[1];
  if (!payload) return null;
  try {
    const json = atob(payload.replace(/-/g, "+").replace(/_/g, "/"));
    const exp = (JSON.parse(json) as { exp?: unknown }).exp;
    return typeof exp === "number" ? exp * 1000 : null;
  } catch {
    return null;
  }
}

/** Access token đã hoặc sắp hết hạn. Không đọc được `exp` (token lạ) thì để backend quyết định. */
export function needsRefresh(token: string, now = Date.now()): boolean {
  const exp = tokenExpiryMs(token);
  return exp !== null && exp - now <= REFRESH_SKEW_MS;
}

export type RefreshResult =
  | { status: "ok"; accessToken: string; maxAgeSeconds: number }
  | { status: "expired" } // phiên hết hạn / bị hủy: phải đăng nhập lại
  | { status: "unavailable" }; // không gọi được backend: giữ nguyên cookie, thử lại sau

/** Đổi refresh token lấy access token mới ở backend (`/auth/admin/refresh`). */
export async function refreshAdminToken(refreshToken: string): Promise<RefreshResult> {
  let data: Schema<"AdminRefreshResponse">;
  try {
    const res = await backendFetch("/auth/admin/refresh", {
      method: "POST",
      body: { refreshToken },
      timeoutMs: REFRESH_TIMEOUT_MS,
    });
    if (res.status === 401 || res.status === 403) return { status: "expired" };
    if (!res.ok) return { status: "unavailable" };
    // Trong try: hết giờ chờ cũng có thể rơi vào lúc đọc nội dung
    data = (await res.json()) as Schema<"AdminRefreshResponse">;
  } catch {
    return { status: "unavailable" };
  }
  return {
    status: "ok",
    accessToken: data.accessToken,
    maxAgeSeconds: (new Date(data.sessionExpiresAt).getTime() - Date.now()) / 1000,
  };
}

/** Ghi cả hai cookie phiên; hạn cookie theo hạn tuyệt đối của phiên (8 giờ). */
export function setSessionCookies(
  res: NextResponse,
  accessToken: string,
  refreshToken: string,
  maxAgeSeconds: number,
) {
  const options = sessionCookieOptions(maxAgeSeconds);
  res.cookies.set(ADMIN_TOKEN_COOKIE, accessToken, options);
  res.cookies.set(ADMIN_REFRESH_COOKIE, refreshToken, options);
}

export function clearSessionCookies(res: NextResponse) {
  res.cookies.delete(ADMIN_TOKEN_COOKIE);
  res.cookies.delete(ADMIN_REFRESH_COOKIE);
}
