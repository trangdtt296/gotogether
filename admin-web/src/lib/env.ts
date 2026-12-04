import { z } from "zod";

// Next.js chỉ nhúng biến NEXT_PUBLIC_* khi được gọi trực tiếp, nên liệt kê từng biến.
// Không có giá trị mặc định: thiếu biến thì báo lỗi ngay lúc build / chạy, không âm thầm gọi nhầm
// máy chủ. Máy dev lấy từ `.env.development`, test lấy từ cùng file (vitest.config.mts).
const schema = z.object({
  appEnv: z.enum(["dev", "prod"]),
  apiBaseUrl: z.url(),
});

export const env = schema.parse({
  appEnv: process.env.NEXT_PUBLIC_APP_ENV,
  apiBaseUrl: process.env.NEXT_PUBLIC_API_BASE_URL,
});

export const isDev = env.appEnv === "dev";
