/** Header bảo mật cố định cho mọi đường dẫn, kể cả file tĩnh (gắn ở `next.config.ts`). */
export const SECURITY_HEADERS = [
  { key: "X-Frame-Options", value: "DENY" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
];

/** Header mang CSP: Next.js đọc nonce từ header này của request để gắn vào script của nó. */
export const CSP_HEADER = "Content-Security-Policy";

/** Header đưa nonce cho `layout.tsx` gắn vào script tự viết. */
export const NONCE_HEADER = "x-nonce";

export function createNonce(): string {
  return btoa(crypto.randomUUID());
}

/**
 * CSP của Web admin: script chỉ chạy khi có nonce của đúng lượt tải trang; trình duyệt chỉ gọi API
 * qua BFF cùng tên miền. Ảnh cho mọi nguồn https vì ảnh người dùng và ô bản đồ nằm ở tên miền khác,
 * đổi theo môi trường. `style-src` cần `unsafe-inline` vì React, Radix và Leaflet đặt style tại chỗ.
 */
export function contentSecurityPolicy(nonce: string): string {
  const dev = process.env.NODE_ENV === "development";
  return [
    "default-src 'self'",
    // React ở bản dev dùng eval để dựng lại vết lỗi
    `script-src 'self' 'nonce-${nonce}' 'strict-dynamic'${dev ? " 'unsafe-eval'" : ""}`,
    "style-src 'self' 'unsafe-inline'",
    // Máy dev lưu ảnh ở địa chỉ http
    `img-src 'self' data: blob: https:${dev ? " http:" : ""}`,
    "font-src 'self'",
    `connect-src 'self'${dev ? " ws:" : ""}`,
    "object-src 'none'",
    "base-uri 'self'",
    "form-action 'self'",
    "frame-ancestors 'none'",
  ].join("; ");
}
