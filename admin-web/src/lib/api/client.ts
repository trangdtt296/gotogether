import createClient from "openapi-fetch";
import { env } from "@/lib/env";
import { NetworkError, toApiError } from "@/lib/http";
import type { components, paths } from "./schema";

/**
 * Client gọi backend, kiểu dữ liệu sinh từ contracts/openapi (`npm run gen:api`).
 * Đường dẫn, tham số, body, kết quả đều được kiểm tra kiểu khi build.
 *
 * KAN-32 (ADM-01) sẽ chuyển sang mô hình BFF: gọi `/api/...` của chính web admin, server Next gắn
 * token từ cookie httpOnly. Khi đó chỉ đổi `baseUrl` ở đây.
 */
export const api = createClient<paths>({
  baseUrl: env.apiBaseUrl,
  credentials: "include",
  // Gọi globalThis.fetch lúc chạy (không giữ bản fetch lúc tạo client) để MSW chặn được khi test
  fetch: (request: Request) => globalThis.fetch(request),
  headers: { Accept: "application/json", "Accept-Language": "vi" },
});

/** Kiểu schema dùng ở UI, ví dụ `Schema<"HealthResponse">`. */
export type Schema<K extends keyof components["schemas"]> = components["schemas"][K];

type ApiResult<T> = { data?: T; error?: unknown; response: Response };

/**
 * Chờ lời gọi `api.GET/POST/...`, trả `data` khi thành công; lỗi HTTP ném {@link ApiError} có mã
 * MSG, không kết nối được ném {@link NetworkError}. Dùng làm `queryFn` / `mutationFn`.
 */
export async function unwrap<T>(request: Promise<ApiResult<T>>): Promise<T> {
  let result: ApiResult<T>;
  try {
    result = await request;
  } catch {
    throw new NetworkError();
  }
  if (!result.response.ok) throw toApiError(result.response.status, result.error);
  return result.data as T;
}
