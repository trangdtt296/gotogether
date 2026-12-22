import { NetworkError, toApiError } from "@/lib/http";
import type { LoginStep } from "./types";

/**
 * Gọi route handler phiên của chính web admin (`app/api/session/...`). Server Next giữ token trong
 * cookie HttpOnly; trình duyệt chỉ nhận bước tiếp theo. Lỗi ném `ApiError` (có mã MSG) hoặc
 * {@link NetworkError} như client API chung.
 */
async function post<T>(path: string, body?: unknown): Promise<T> {
  let res: Response;
  try {
    res = await fetch(path, {
      method: "POST",
      credentials: "same-origin",
      headers: { "content-type": "application/json", accept: "application/json" },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch {
    throw new NetworkError();
  }
  if (!res.ok) {
    const problem: unknown = await res.json().catch(() => undefined);
    throw toApiError(res.status, problem);
  }
  return (res.status === 204 ? undefined : await res.json()) as T;
}

/** AC-01: Email + Mật khẩu. */
export const loginWithPassword = (email: string, password: string) =>
  post<LoginStep>("/api/session/login", { email, password });

/** BR-04, A2: mã xác thực 6 số. */
export const verifyTotp = (code: string) => post<LoginStep>("/api/session/login/totp", { code });

/** A1: gửi link đặt lại mật khẩu (luôn thành công, MSG-A01-04). */
export const requestPasswordReset = (email: string) =>
  post<void>("/api/session/password/forgot", { email });

/** A1, A2: link còn dùng được không và có phải link mời không (không tiêu thụ link). */
export const checkPasswordLink = (token: string) =>
  post<{ valid: boolean; invite: boolean }>("/api/session/password/check", { token });

/** A1, A2: đặt mật khẩu mới qua link trong email. */
export const resetPassword = (token: string, newPassword: string) =>
  post<void>("/api/session/password/reset", { token, newPassword });

/** Đăng xuất phiên hiện tại. */
export const logout = () => post<void>("/api/session/logout");
