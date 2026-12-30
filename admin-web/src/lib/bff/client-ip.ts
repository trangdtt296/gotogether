import type { NextRequest } from "next/server";
import { serverEnv } from "@/lib/server-env";

/**
 * Gửi IP người dùng cho backend (nhật ký ADM-25, giới hạn theo IP). Proxy giữa web và backend ghi
 * đè hoặc nối thêm `x-forwarded-for`, nên chuỗi gốc đi trong header riêng kèm khóa chung; backend
 * chỉ tin khi khóa đúng (`ClientIpFilter`). Thiếu khóa web vẫn chạy, backend ghi cảnh báo vào log.
 */
export function setClientIpHeaders(headers: Headers, req: NextRequest) {
  const forwardedFor = req.headers.get("x-forwarded-for");
  if (!forwardedFor) return;
  headers.set("x-forwarded-for", forwardedFor);
  headers.set("x-gt-forwarded-for", forwardedFor);
  const secret = serverEnv().webProxySecret;
  if (secret) headers.set("x-gt-proxy-secret", secret);
}
