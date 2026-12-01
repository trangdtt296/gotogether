import { NextResponse, type NextRequest } from "next/server";
import { ADMIN_TOKEN_COOKIE } from "@/lib/auth/session";

/**
 * Next.js 16 Proxy (trước đây là middleware): chặn trang quản trị khi chưa đăng nhập.
 * Chỉ kiểm tra có cookie phiên; token thật được backend kiểm tra ở mỗi lời gọi.
 * Dev có thể bỏ qua bằng biến server `AUTH_BYPASS=true` (không có tiền tố NEXT_PUBLIC_
 * nên không bị đóng gói vào code chạy trên trình duyệt).
 */
export function proxy(req: NextRequest) {
  if (process.env.AUTH_BYPASS === "true") return NextResponse.next();
  if (req.cookies.get(ADMIN_TOKEN_COOKIE)) return NextResponse.next();
  const url = req.nextUrl.clone();
  url.pathname = "/login";
  url.searchParams.set("next", req.nextUrl.pathname);
  return NextResponse.redirect(url);
}

// Mọi trang trừ đăng nhập, trang công khai, file tĩnh.
export const config = {
  matcher: ["/((?!login|delete-account|_next|favicon.ico|.*\\..*).*)"],
};
