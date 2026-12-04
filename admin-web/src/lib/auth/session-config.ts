/** Cookie chứa access token admin (đặt khi đăng nhập – làm ở KAN-32 / ADM-01). */
export const ADMIN_TOKEN_COOKIE = "gt_admin_token";

/**
 * Bỏ qua đăng nhập khi dev (`AUTH_BYPASS=true`, biến chỉ đọc ở server nên không lọt vào code
 * trình duyệt). Bản build prod luôn trả `false`, kể cả khi biến bị đặt nhầm.
 */
export function isAuthBypassed(): boolean {
  return process.env.NODE_ENV !== "production" && process.env.AUTH_BYPASS === "true";
}
