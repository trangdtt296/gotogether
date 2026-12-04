import { NextResponse, type NextRequest } from "next/server";
import { backendFetch, backendUnavailable, problem, relayError } from "@/lib/bff/backend";
import { isSameOrigin } from "@/lib/bff/forward";

/**
 * Chuyển một yêu cầu không cần phiên (quên / đặt lại mật khẩu, ADM-01 A1, A2) tới backend
 * `/auth/admin/...`. Chỉ chuyển các trường được liệt kê.
 */
export async function relayPublicPost(
  req: NextRequest,
  backendPath: string,
  fields: readonly string[],
): Promise<NextResponse> {
  if (!isSameOrigin(req)) {
    return problem(403, "ERR_FORBIDDEN", "Yêu cầu không đến từ trang quản trị.");
  }
  let input: Record<string, unknown>;
  try {
    input = (await req.json()) as Record<string, unknown>;
  } catch {
    return problem(400, "ERR_BAD_REQUEST", "Yêu cầu không hợp lệ.");
  }
  const body = Object.fromEntries(fields.map((f) => [f, input[f]]));
  let upstream: Response;
  try {
    upstream = await backendFetch(backendPath, { method: "POST", body, req });
  } catch {
    return backendUnavailable();
  }
  if (!upstream.ok) return relayError(upstream);
  return new NextResponse(null, { status: 204 });
}
