import { NextResponse, type NextRequest } from "next/server";
import {
  clearSessionCookies,
  needsRefresh,
  refreshAdminToken,
  setSessionCookies,
} from "@/lib/auth/refresh";
import { ADMIN_REFRESH_COOKIE, ADMIN_TOKEN_COOKIE } from "@/lib/auth/session-config";
import { serverEnv } from "@/lib/server-env";

/**
 * BFF (Backend for Frontend): trình duyệt gọi `/api/...` của chính web admin, server Next gắn access
 * token từ cookie httpOnly rồi chuyển tiếp tới backend. JavaScript trên trình duyệt không đọc được
 * token (chống XSS lấy token); địa chỉ backend chỉ server biết.
 *
 * - Chỉ chuyển tiếp `/admin/...` và `/public/...` (API của web admin), đường dẫn khác trả 404.
 * - Chống CSRF: method thay đổi dữ liệu phải đến từ chính trang web (header `Origin` cùng host, hoặc
 *   `Sec-Fetch-Site: same-origin`). Cookie phiên còn đặt `SameSite=Strict` (ADM-01 mục 12).
 * - Access token sắp hết hạn (hoặc backend trả 401) thì đổi bằng refresh token rồi gửi lại một lần;
 *   đổi không được (phiên hết hạn ADM-01 BR-05, bị hủy) thì xóa cookie.
 * - Backend không trả lời kịp: 504, không kết nối được: 502; cả hai giữ nguyên cookie phiên.
 */
const ALLOWED_ROOTS = new Set(["admin", "public"]);
const SAFE_METHODS = new Set(["GET", "HEAD", "OPTIONS"]);
/** Thời gian chờ backend, tính cả lúc nhận nội dung. Ghi / tải tệp lên cần lâu hơn. */
const READ_TIMEOUT_MS = 20_000;
const WRITE_TIMEOUT_MS = 60_000;
// x-forwarded-for: chuyển tiếp chuỗi IP do reverse proxy phía trước thêm vào, để backend giới hạn theo
// IP client thật. Proxy đứng trước web admin phải ghi IP client vào cuối chuỗi (mặc định của nginx).
const REQUEST_HEADERS = ["accept", "accept-language", "content-type", "x-forwarded-for"];
// Không chuyển content-length / content-encoding: fetch đã giải nén body nên hai header này không
// còn đúng; Next tự tính lại.
const RESPONSE_HEADERS = [
  "content-type",
  "content-disposition",
  "cache-control",
  "retry-after",
  "x-request-id",
];

function problem(status: number, code: string, detail: string): NextResponse {
  return NextResponse.json(
    { status, code, detail },
    { status, headers: { "content-type": "application/problem+json" } },
  );
}

/** Đoạn đường dẫn hợp lệ: không rỗng, không `.` / `..`, không chứa dấu gạch chéo đã giải mã. */
function isSafeSegment(segment: string): boolean {
  return segment !== "" && segment !== "." && segment !== ".." && !/[/\\]/.test(segment);
}

/** Yêu cầu đến từ chính trang web admin (không phải trang khác gửi kèm cookie). */
export function isSameOrigin(req: NextRequest): boolean {
  const origin = req.headers.get("origin");
  if (origin) {
    const host = req.headers.get("x-forwarded-host") ?? req.headers.get("host");
    try {
      return new URL(origin).host === host;
    } catch {
      return false;
    }
  }
  return req.headers.get("sec-fetch-site") === "same-origin";
}

export async function forward(req: NextRequest, segments: string[]): Promise<NextResponse> {
  if (!segments.every(isSafeSegment) || !ALLOWED_ROOTS.has(segments[0] ?? "")) {
    return problem(404, "ERR_NOT_FOUND", "Không tìm thấy đường dẫn.");
  }
  if (!SAFE_METHODS.has(req.method) && !isSameOrigin(req)) {
    return problem(403, "ERR_FORBIDDEN", "Yêu cầu không đến từ trang quản trị.");
  }

  const target = new URL(`${serverEnv().apiBaseUrl}/${segments.map(encodeURIComponent).join("/")}`);
  target.search = req.nextUrl.search;

  let token = req.cookies.get(ADMIN_TOKEN_COOKIE)?.value;
  const refreshToken = req.cookies.get(ADMIN_REFRESH_COOKIE)?.value;
  const body = SAFE_METHODS.has(req.method) ? undefined : await req.arrayBuffer();
  // Gộp vào một object: các hàm con ghi vào đây, TypeScript không thu hẹp kiểu sai như với `let`
  const state: {
    renewed: { accessToken: string; maxAgeSeconds: number } | null;
    sessionEnded: boolean;
    refreshUnavailable: boolean;
  } = { renewed: null, sessionEnded: false, refreshUnavailable: false };

  /** Đổi token; trả `true` nếu có token mới để gửi lại. */
  async function renew(): Promise<boolean> {
    if (!refreshToken) return false;
    const result = await refreshAdminToken(refreshToken);
    if (result.status === "ok") {
      state.renewed = result;
      state.refreshUnavailable = false;
      token = result.accessToken;
      return true;
    }
    if (result.status === "expired") state.sessionEnded = true;
    else state.refreshUnavailable = true;
    return false;
  }

  const send = () => {
    const headers = new Headers();
    for (const name of REQUEST_HEADERS) {
      const value = req.headers.get(name);
      if (value) headers.set(name, value);
    }
    if (token) headers.set("authorization", `Bearer ${token}`);
    return fetch(target, {
      method: req.method,
      headers,
      body,
      redirect: "manual",
      cache: "no-store",
      signal: AbortSignal.timeout(
        SAFE_METHODS.has(req.method) ? READ_TIMEOUT_MS : WRITE_TIMEOUT_MS,
      ),
    });
  };

  if (token && needsRefresh(token)) await renew();

  let upstream: Response;
  try {
    upstream = await send();
    // Token bị từ chối (hết hạn sớm hơn dự kiến): đổi một lần rồi gửi lại
    if (
      upstream.status === 401 &&
      token &&
      !state.renewed &&
      !state.sessionEnded &&
      (await renew())
    ) {
      upstream = await send();
    }
  } catch (error) {
    if (error instanceof Error && error.name === "TimeoutError") {
      return problem(504, "ERR_INTERNAL", "Máy chủ chưa trả lời.");
    }
    // Không kết nối được backend: 502, web hiện "Hệ thống đang bận" (MSG-A01-06)
    return problem(502, "ERR_INTERNAL", "Không kết nối được máy chủ.");
  }

  // 401 chỉ vì chưa đổi được token (máy chủ chưa trả lời), không phải hết phiên: không xóa cookie
  if (upstream.status === 401 && state.refreshUnavailable && !state.sessionEnded) {
    await upstream.body?.cancel().catch(() => {}); // phản hồi có thể đã quá giờ chờ
    return problem(502, "ERR_INTERNAL", "Không kết nối được máy chủ.");
  }

  const resHeaders = new Headers();
  for (const name of RESPONSE_HEADERS) {
    const value = upstream.headers.get(name);
    if (value) resHeaders.set(name, value);
  }
  const hasBody = upstream.status !== 204 && upstream.status !== 304 && req.method !== "HEAD";
  const res = new NextResponse(hasBody ? upstream.body : null, {
    status: upstream.status,
    headers: resHeaders,
  });
  if (state.renewed && refreshToken && upstream.status !== 401) {
    const { accessToken, maxAgeSeconds } = state.renewed;
    setSessionCookies(res, accessToken, refreshToken, maxAgeSeconds);
  } else if (upstream.status === 401 && token) {
    clearSessionCookies(res);
  }
  return res;
}
