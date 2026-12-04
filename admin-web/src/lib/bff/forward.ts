import { NextResponse, type NextRequest } from "next/server";
import { ADMIN_TOKEN_COOKIE } from "@/lib/auth/session-config";
import { serverEnv } from "@/lib/server-env";

/**
 * BFF (Backend for Frontend): trình duyệt gọi `/api/...` của chính web admin, server Next gắn access
 * token từ cookie httpOnly rồi chuyển tiếp tới backend. JavaScript trên trình duyệt không đọc được
 * token (chống XSS lấy token); địa chỉ backend chỉ server biết.
 *
 * - Chỉ chuyển tiếp `/admin/...` và `/public/...` (API của web admin), đường dẫn khác trả 404.
 * - Chống CSRF: method thay đổi dữ liệu phải đến từ chính trang web (header `Origin` cùng host, hoặc
 *   `Sec-Fetch-Site: same-origin`). Cookie phiên còn đặt `SameSite=Strict` (ADM-01 mục 12).
 * - Backend trả 401 (phiên hết hạn ADM-01 BR-05, bị hủy) thì xóa cookie.
 */
const ALLOWED_ROOTS = new Set(["admin", "public"]);
const SAFE_METHODS = new Set(["GET", "HEAD", "OPTIONS"]);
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

  const headers = new Headers();
  for (const name of REQUEST_HEADERS) {
    const value = req.headers.get(name);
    if (value) headers.set(name, value);
  }
  const token = req.cookies.get(ADMIN_TOKEN_COOKIE)?.value;
  if (token) headers.set("authorization", `Bearer ${token}`);

  let upstream: Response;
  try {
    upstream = await fetch(target, {
      method: req.method,
      headers,
      body: SAFE_METHODS.has(req.method) ? undefined : await req.arrayBuffer(),
      redirect: "manual",
      cache: "no-store",
    });
  } catch {
    // Không kết nối được backend: 502, web hiện "Hệ thống đang bận" (MSG-A01-06)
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
  if (upstream.status === 401 && token) res.cookies.delete(ADMIN_TOKEN_COOKIE);
  return res;
}
