import type { Metadata } from "next";
import { headers } from "next/headers";
import { Be_Vietnam_Pro, Manrope, Nunito, Plus_Jakarta_Sans } from "next/font/google";
import { Providers } from "./providers";
import { DESIGN_INIT_SCRIPT } from "@/lib/design/design-init-script";
import { NONCE_HEADER } from "@/lib/security-headers";
import "@/styles/globals.css";

const nunito = Nunito({ subsets: ["latin", "vietnamese"], variable: "--font-nunito" });
const beVietnamPro = Be_Vietnam_Pro({
  subsets: ["latin", "vietnamese"],
  weight: ["400", "500", "600", "700", "800"],
  variable: "--font-be-vietnam-pro",
});

const manrope = Manrope({ subsets: ["latin", "vietnamese"], variable: "--font-manrope" });
// Chỉ bộ "Tím neon" dùng nên không tải trước
const jakarta = Plus_Jakarta_Sans({
  subsets: ["latin", "vietnamese"],
  variable: "--font-jakarta",
  preload: false,
});

export const metadata: Metadata = {
  title: "GoTogether Admin",
  description: "Quản trị GoTogether",
};

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  // Đọc header nên mọi trang dựng theo từng lượt tải, script mới có nonce khớp CSP
  const nonce = (await headers()).get(NONCE_HEADER) ?? undefined;
  return (
    // Script bên dưới gắn data-design trước khi React chạy nên thuộc tính <html> khác bản máy chủ
    <html
      lang="vi"
      className={`${nunito.variable} ${beVietnamPro.variable} ${manrope.variable} ${jakarta.variable}`}
      suppressHydrationWarning
    >
      <head>
        {/* Trình duyệt giấu giá trị nonce nên React thấy khác bản máy chủ */}
        <script
          nonce={nonce}
          suppressHydrationWarning
          dangerouslySetInnerHTML={{ __html: DESIGN_INIT_SCRIPT }}
        />
      </head>
      <body>
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
