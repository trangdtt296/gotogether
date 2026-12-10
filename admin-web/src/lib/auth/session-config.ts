/** Cookie chứa access token admin (đặt khi đăng nhập, ADM-01). JavaScript trình duyệt không đọc được. */
export const ADMIN_TOKEN_COOKIE = "gt_admin_token";

/**
 * Cookie chứa refresh token admin (HttpOnly). Access token chỉ sống vài phút; BFF / proxy dùng
 * refresh token đổi token mới trong lúc phiên còn hiệu lực (ADM-01 BR-05).
 */
export const ADMIN_REFRESH_COOKIE = "gt_admin_refresh";

/** Cookie giữ vé tạm giữa bước mật khẩu và bước mã xác thực 2 bước (ADM-01 BR-04), hạn 5 phút. */
export const ADMIN_CHALLENGE_COOKIE = "gt_admin_challenge";

/** Header proxy gắn đường dẫn đang mở, để hết phiên thì về ADM-01 rồi quay lại đúng trang (BR-05). */
export const PATHNAME_HEADER = "x-gt-pathname";

/**
 * Thuộc tính cookie phiên (ADM-01 mục 12): HttpOnly, Secure (bản build prod), SameSite=Strict.
 * `maxAgeSeconds` theo hạn tuyệt đối của phiên (8 giờ, BR-05).
 */
export function sessionCookieOptions(maxAgeSeconds: number) {
  return {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "strict" as const,
    path: "/",
    maxAge: Math.max(0, Math.floor(maxAgeSeconds)),
  };
}

/**
 * Bỏ qua đăng nhập khi dev (`AUTH_BYPASS=true`, biến chỉ đọc ở server nên không lọt vào code
 * trình duyệt). Bản build prod luôn trả `false`, kể cả khi biến bị đặt nhầm.
 */
export function isAuthBypassed(): boolean {
  return process.env.NODE_ENV !== "production" && process.env.AUTH_BYPASS === "true";
}

/**
 * Trang được quay lại sau khi đăng nhập (`?next=`): chỉ nhận đường dẫn nội bộ bắt đầu bằng một dấu
 * `/`, không nhận `//host` hay `/\host` (chống chuyển hướng ra trang ngoài).
 */
export function safeNextPath(next: string | null | undefined): string | null {
  if (!next || !next.startsWith("/") || next.startsWith("//") || next.startsWith("/\\")) {
    return null;
  }
  if (next === "/login" || next.startsWith("/login?") || next.startsWith("/login/")) return null;
  return next;
}
