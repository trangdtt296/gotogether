import { z } from "zod";

/**
 * Biến môi trường chỉ đọc ở server (route handler BFF), không có tiền tố `NEXT_PUBLIC_` nên không
 * lọt vào code trình duyệt. Đọc khi dùng lần đầu (không đọc lúc import) để bước build không cần biến
 * này. Thiếu hoặc sai thì báo lỗi ngay, không âm thầm gọi nhầm máy chủ.
 */
const schema = z.object({
  /** Địa chỉ backend, vd `http://localhost:8088/api/v1`. Trình duyệt không gọi thẳng địa chỉ này. */
  apiBaseUrl: z.url(),
});

let cached: z.infer<typeof schema> | undefined;

export function serverEnv(): z.infer<typeof schema> {
  cached ??= schema.parse({ apiBaseUrl: process.env.API_BASE_URL });
  return cached;
}
