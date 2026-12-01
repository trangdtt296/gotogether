import { NextResponse, type NextRequest } from "next/server";
import { ADMIN_TOKEN_COOKIE } from "@/lib/auth/session";

/** Chặn trang quản trị khi chưa đăng nhập. Dev có thể bỏ qua bằng NEXT_PUBLIC_AUTH_BYPASS=true. */
export function middleware(req: NextRequest) {
  if (process.env.NEXT_PUBLIC_AUTH_BYPASS === "true") return NextResponse.next();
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
