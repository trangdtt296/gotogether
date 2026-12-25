import { NextResponse, type NextRequest } from "next/server";
import { serverEnv } from "@/lib/server-env";

/**
 * Gọi backend từ server Next (route handler đăng nhập, đọc phiên). Chỉ dùng ở server: địa chỉ
 * backend và token không xuống trình duyệt.
 */
export async function backendFetch(
  path: string,
  init: {
    method?: string;
    token?: string;
    body?: unknown;
    req?: NextRequest;
    timeoutMs?: number;
  } = {},
): Promise<Response> {
  const headers = new Headers({ accept: "application/json", "accept-language": "vi" });
  if (init.body !== undefined) headers.set("content-type", "application/json");
  if (init.token) headers.set("authorization", `Bearer ${init.token}`);
  // IP / trình duyệt của người dùng cho nhật ký đăng nhập (ADM-01 mục 11)
  const forwardedFor = init.req?.headers.get("x-forwarded-for");
  if (forwardedFor) headers.set("x-forwarded-for", forwardedFor);
  const userAgent = init.req?.headers.get("user-agent");
  if (userAgent) headers.set("user-agent", userAgent);
  return fetch(`${serverEnv().apiBaseUrl}${path}`, {
    method: init.method ?? "GET",
    headers,
    body: init.body === undefined ? undefined : JSON.stringify(init.body),
    cache: "no-store",
    redirect: "manual",
    signal: init.timeoutMs ? AbortSignal.timeout(init.timeoutMs) : undefined,
  });
}

/** Lỗi dạng ProblemDetail cùng khuôn với backend (để `lib/http.ts` đọc được mã MSG). */
export function problem(status: number, code: string, detail: string): NextResponse {
  return NextResponse.json(
    { status, code, detail },
    { status, headers: { "content-type": "application/problem+json" } },
  );
}

/** Không kết nối được backend: 502, web hiện "Hệ thống đang bận" (MSG-A01-06). */
export function backendUnavailable(): NextResponse {
  return problem(502, "ERR_INTERNAL", "Không kết nối được máy chủ.");
}

/** Chuyển nguyên lỗi của backend (status + body ProblemDetail) xuống trình duyệt. */
export async function relayError(upstream: Response): Promise<NextResponse> {
  const body = await upstream.text();
  return new NextResponse(body || null, {
    status: upstream.status,
    headers: {
      "content-type": upstream.headers.get("content-type") ?? "application/problem+json",
    },
  });
}
