import { NextResponse, type NextRequest } from "next/server";
import type { Schema } from "@/lib/api/client";
import { setSessionCookies } from "@/lib/auth/refresh";
import { ADMIN_CHALLENGE_COOKIE, sessionCookieOptions } from "@/lib/auth/session-config";
import { backendFetch, backendUnavailable, problem, relayError } from "@/lib/bff/backend";
import { isSameOrigin } from "@/lib/bff/forward";
import type { LoginStep } from "@/features/auth/types";

/** Vé 2 bước sống 5 phút như ở backend. */
const CHALLENGE_MAX_AGE_SECONDS = 5 * 60;

/**
 * Route handler một bước đăng nhập (mật khẩu hoặc mã 2 bước): gọi backend, giữ access token / vé 2
 * bước trong cookie HttpOnly, chỉ trả cho trình duyệt bước tiếp theo.
 */
export async function loginStep(
  req: NextRequest,
  backendPath: string,
  buildBody: (input: Record<string, unknown>, challenge: string | undefined) => unknown,
): Promise<NextResponse> {
  if (!isSameOrigin(req)) {
    return problem(403, "ERR_FORBIDDEN", "Yêu cầu không đến từ trang quản trị.");
  }
  let input: Record<string, unknown>;
  try {
    input = (await req.json()) as Record<string, unknown>;
  } catch {
    return problem(400, "ERR_BAD_REQUEST", "Yêu cầu không hợp lệ.");
  }
  const challenge = req.cookies.get(ADMIN_CHALLENGE_COOKIE)?.value;

  let upstream: Response;
  try {
    upstream = await backendFetch(backendPath, {
      method: "POST",
      body: buildBody(input, challenge),
      req,
    });
  } catch {
    return backendUnavailable();
  }
  if (!upstream.ok) {
    const res = await relayError(upstream);
    // Vé hết hạn / tài khoản bị khóa: bỏ vé, người dùng nhập lại mật khẩu
    if (upstream.status !== 401) res.cookies.delete(ADMIN_CHALLENGE_COOKIE);
    return res;
  }

  const data = (await upstream.json()) as Schema<"AdminLoginResponse">;
  if (data.step === "AUTHENTICATED") {
    if (!data.accessToken || !data.refreshToken || !data.sessionExpiresAt) {
      return backendUnavailable();
    }
    const res = NextResponse.json<LoginStep>({ step: data.step, role: data.role });
    const maxAge = (new Date(data.sessionExpiresAt).getTime() - Date.now()) / 1000;
    setSessionCookies(res, data.accessToken, data.refreshToken, maxAge);
    res.cookies.delete(ADMIN_CHALLENGE_COOKIE);
    return res;
  }
  const res = NextResponse.json<LoginStep>(
    data.step === "TOTP_SETUP_REQUIRED"
      ? { step: data.step, totpSecret: data.totpSecret, totpUri: data.totpUri }
      : { step: data.step },
  );
  if (data.challengeToken) {
    res.cookies.set(
      ADMIN_CHALLENGE_COOKIE,
      data.challengeToken,
      sessionCookieOptions(CHALLENGE_MAX_AGE_SECONDS),
    );
  }
  return res;
}
