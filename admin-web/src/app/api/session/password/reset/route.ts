import type { NextRequest } from "next/server";
import { relayPublicPost } from "@/features/auth/server/relay-public";

/** ADM-01 A1, A2: đặt mật khẩu qua link → backend `/auth/admin/password/reset`. */
export const dynamic = "force-dynamic";

export function POST(req: NextRequest) {
  return relayPublicPost(req, "/auth/admin/password/reset", ["token", "newPassword"]);
}
