import { NextResponse, type NextRequest } from "next/server";
import { ADMIN_TOKEN_COOKIE, isAuthBypassed, PATHNAME_HEADER } from "@/lib/auth/session-config";

/**
 * Không cần cookie phiên: ADM-01 Đăng nhập, Quên / đặt lại mật khẩu (A1, A2), ADM-24 Xóa tài khoản
 * (công khai), ADM-26 Điều khoản / Chính sách (công khai, app mở bằng trình duyệt), và BFF `/api` (backend tự kiểm tra token, trả 401 dạng JSON thay vì chuyển trang).
 */
const PUBLIC_PATHS = [
  "/login",
  "/forgot-password",
  "/reset-password",
  "/delete-account",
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
export function proxy(req: NextRequest) {
  const { pathname } = req.nextUrl;
  if (isPublicPath(pathname) || isAuthBypassed()) return NextResponse.next();
  if (req.cookies.get(ADMIN_TOKEN_COOKIE)) {
    const headers = new Headers(req.headers);
    headers.set(PATHNAME_HEADER, pathname + req.nextUrl.search);
    return NextResponse.next({ request: { headers } });
  }
  const url = req.nextUrl.clone();
  url.pathname = "/login";
  url.search = "";
  url.searchParams.set("next", pathname);
  return NextResponse.redirect(url);
}

// Mọi đường dẫn trừ file build của Next; trang công khai và file tĩnh lọc ở `isPublicPath`.
export const config = {
  matcher: ["/((?!_next/).*)"],
};
