import { NextResponse, type NextRequest } from "next/server";
import { backendFetch, backendUnavailable, problem, relayError } from "@/lib/bff/backend";
import { isSameOrigin } from "@/lib/bff/forward";

/** ADM-01 A1, A2: kiểm tra link khi mở trang → backend `/auth/admin/password/check`. */
export const dynamic = "force-dynamic";

export async function POST(req: NextRequest) {
  if (!isSameOrigin(req)) {
    return problem(403, "ERR_FORBIDDEN", "Yêu cầu không đến từ trang quản trị.");
  }
  let input: { token?: unknown };
  try {
    input = (await req.json()) as { token?: unknown };
  } catch {
    return problem(400, "ERR_BAD_REQUEST", "Yêu cầu không hợp lệ.");
  }
  let upstream: Response;
  try {
    upstream = await backendFetch("/auth/admin/password/check", {
      method: "POST",
      body: { token: input.token },
      req,
    });
  } catch {
    return backendUnavailable();
  }
  if (!upstream.ok) return relayError(upstream);
  return NextResponse.json((await upstream.json()) as unknown);
}
