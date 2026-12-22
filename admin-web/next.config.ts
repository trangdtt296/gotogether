import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  output: "standalone",
  poweredByHeader: false,
  devIndicators: false, // ẩn nút Next.js ở góc dưới khi chạy dev (che tài khoản ở menu trái)
};

export default nextConfig;
