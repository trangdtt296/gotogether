import { z } from "zod";

// Next.js chỉ nhúng biến NEXT_PUBLIC_* khi được gọi trực tiếp, nên liệt kê từng biến.
// Không có giá trị mặc định: thiếu biến thì báo lỗi ngay lúc build / chạy, không âm thầm gọi nhầm
// máy chủ. Máy dev lấy từ `.env.development`, test lấy từ cùng file (vitest.config.mts).
// Địa chỉ backend chỉ server biết (`API_BASE_URL`, lib/server-env.ts); trình duyệt gọi BFF `/api`.
const schema = z.object({
  appEnv: z.enum(["dev", "prod"]),
  /** Mẫu URL ô nền bản đồ Leaflet `{z}/{x}/{y}` (ADM-18 vẽ vùng thành phố). */
  mapTileUrl: z.string().min(1),
  /** Dòng ghi nguồn bản đồ, bắt buộc theo điều khoản nhà cung cấp ô bản đồ. */
  mapAttribution: z.string().min(1),
});

export const env = schema.parse({
  appEnv: process.env.NEXT_PUBLIC_APP_ENV,
  mapTileUrl: process.env.NEXT_PUBLIC_MAP_TILE_URL,
  mapAttribution: process.env.NEXT_PUBLIC_MAP_ATTRIBUTION,
});

/** Đường dẫn BFF của web admin (`app/api/[...path]/route.ts`), chuyển tiếp tới backend. */
export const API_PROXY_PATH = "/api";

export const isDev = env.appEnv === "dev";
