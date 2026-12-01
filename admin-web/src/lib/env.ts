import { z } from "zod";

// Next.js chỉ nhúng biến NEXT_PUBLIC_* khi được gọi trực tiếp, nên liệt kê từng biến.
const schema = z.object({
  appEnv: z.enum(["dev", "prod"]),
  apiBaseUrl: z.url(),
});

export const env = schema.parse({
  appEnv: process.env.NEXT_PUBLIC_APP_ENV ?? "dev",
  apiBaseUrl: process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:8088/api/v1",
});

export const isDev = env.appEnv === "dev";
