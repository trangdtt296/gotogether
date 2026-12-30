import type { NextConfig } from "next";
// Trang dựng theo từng lượt tải (CSP có nonce) nên build không tự chạy tới env.ts: nạp ở đây để thiếu
// biến NEXT_PUBLIC_* thì hỏng ngay lúc build, không đợi tới khi người dùng mở trang
import "./src/lib/env";
import { SECURITY_HEADERS } from "./src/lib/security-headers";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  output: "standalone",
  poweredByHeader: false,
  devIndicators: false, // ẩn nút Next.js ở góc dưới khi chạy dev (che tài khoản ở menu trái)
  headers: async () => [{ source: "/:path*", headers: SECURITY_HEADERS }],
};

export default nextConfig;
