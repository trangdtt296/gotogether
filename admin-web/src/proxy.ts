import { NextResponse, type NextRequest } from "next/server";
import {
  clearSessionCookies,
  needsRefresh,
  refreshAdminToken,
  setSessionCookies,
} from "@/lib/auth/refresh";
import {
  ADMIN_REFRESH_COOKIE,
  ADMIN_TOKEN_COOKIE,
  isAuthBypassed,
  PATHNAME_HEADER,
} from "@/lib/auth/session-config";
import {
  contentSecurityPolicy,
  createNonce,
  CSP_HEADER,
  NONCE_HEADER,
} from "@/lib/security-headers";

/**
 * Không cần cookie phiên: ADM-01 Đăng nhập, Quên / đặt lại mật khẩu (A1, A2), ADM-24 Xóa tài khoản,
 * tải bản sao dữ liệu (công khai), ADM-26 Điều khoản / Chính sách (công khai, app mở bằng trình duyệt), và BFF `/api` (backend tự kiểm tra token, trả 401 dạng JSON thay vì chuyển trang).
 */
const PUBLIC_PATHS = [
  "/login",
  "/forgot-password",
  "/reset-password",
  "/delete-account",
  "/data-export",
  "/terms",
  "/sensitive-data-policy",
  "/api",
];

/** File tĩnh trong `public/` (chỉ các đuôi file thật, không bỏ qua mọi đường dẫn có dấu chấm). */
const STATIC_FILE = /\.(?:ico|png|jpe?g|gif|svg|webp|avif|txt|xml|webmanifest|woff2?)$/i;

/** Đường dẫn không cần phiên: trang công khai (đúng đường dẫn hoặc trang con) và file tĩnh. */
export function isPublicPath(pathname: string): boolean {
  if (STATIC_FILE.test(pathname)) return true;
  return PUBLIC_PATHS.some((p) => pathname === p || pathname.startsWith(`${p}/`));
}

/**
 * Next.js 16 Proxy (trước đây là middleware): chặn trang quản trị khi chưa đăng nhập.
 * Chỉ kiểm tra có cookie phiên; token thật được backend kiểm tra ở mỗi lời gọi, quyền theo màn
 * hình kiểm tra ở `(admin)/layout.tsx` + `requireScreen()`. Gắn đường dẫn đang mở vào header để
 * khi phiên hết hạn ở server vẫn quay lại được đúng trang sau khi đăng nhập (ADM-01 BR-05).
 */
export async function proxy(req: NextRequest) {
  const { pathname } = req.nextUrl;
  if (isPublicPath(pathname) || isAuthBypassed()) return nextWithCsp(req);
  const token = req.cookies.get(ADMIN_TOKEN_COOKIE)?.value;
  if (!token) return redirectToLogin(req);

  // Access token ngắn hạn: đổi bằng refresh token ngay tại đây, vì Server Component không ghi được
  // cookie. Trang render sau đó đọc được token mới qua cookie của request.
  const refreshToken = req.cookies.get(ADMIN_REFRESH_COOKIE)?.value;
  let renewed: { accessToken: string; maxAgeSeconds: number } | null = null;
  if (refreshToken && needsRefresh(token)) {
    const result = await refreshAdminToken(refreshToken);
    if (result.status === "expired") return redirectToLogin(req);
    if (result.status === "ok") {
      renewed = result;
      req.cookies.set(ADMIN_TOKEN_COOKIE, result.accessToken);
    }
  }
  const res = nextWithCsp(req, { [PATHNAME_HEADER]: pathname + req.nextUrl.search });
  if (renewed && refreshToken) {
    setSessionCookies(res, renewed.accessToken, refreshToken, renewed.maxAgeSeconds);
  }
  return res;
}

/** Cho qua, kèm CSP có nonce mới: ở request để Next.js gắn nonce, ở response để trình duyệt áp dụng. */
function nextWithCsp(req: NextRequest, extra: Record<string, string> = {}) {
  const nonce = createNonce();
  const csp = contentSecurityPolicy(nonce);
  const headers = new Headers(req.headers);
  headers.set(NONCE_HEADER, nonce);
  headers.set(CSP_HEADER, csp);
  for (const [name, value] of Object.entries(extra)) headers.set(name, value);
  const res = NextResponse.next({ request: { headers } });
  res.headers.set(CSP_HEADER, csp);
  return res;
}

/** Hết phiên (hoặc chưa đăng nhập): về ADM-01, xóa cookie cũ, đăng nhập xong quay lại trang này. */
function redirectToLogin(req: NextRequest) {
  const url = req.nextUrl.clone();
  const next = url.pathname + url.search; // giữ cả bộ lọc, số trang
  url.pathname = "/login";
  url.search = "";
  url.searchParams.set("next", next);
  const res = NextResponse.redirect(url);
  if (req.cookies.get(ADMIN_TOKEN_COOKIE)) clearSessionCookies(res);
  return res;
}

// Mọi đường dẫn trừ file build của Next; trang công khai và file tĩnh lọc ở `isPublicPath`.
export const config = {
  matcher: ["/((?!_next/).*)"],
};
