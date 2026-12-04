import { z } from "zod";

// Next.js chỉ nhúng biến NEXT_PUBLIC_* khi được gọi trực tiếp, nên liệt kê từng biến.
// Không có giá trị mặc định: thiếu biến thì báo lỗi ngay lúc build / chạy, không âm thầm gọi nhầm
// máy chủ. Máy dev lấy từ `.env.development`, test lấy từ cùng file (vitest.config.mts).
// Địa chỉ backend chỉ server biết (`API_BASE_URL`, lib/server-env.ts); trình duyệt gọi BFF `/api`.
const schema = z.object({
  appEnv: z.enum(["dev", "prod"]),
});

export const env = schema.parse({
  appEnv: process.env.NEXT_PUBLIC_APP_ENV,
});

/** Đường dẫn BFF của web admin (`app/api/[...path]/route.ts`), chuyển tiếp tới backend. */
export const API_PROXY_PATH = "/api";

export const isDev = env.appEnv === "dev";
