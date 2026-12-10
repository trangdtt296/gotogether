import type { NextRequest } from "next/server";
import { relayPublicPost } from "@/features/auth/server/relay-public";

/** ADM-01 A1, A2: kiểm tra link khi mở trang → backend `/auth/admin/password/check`. */
export const dynamic = "force-dynamic";

export function POST(req: NextRequest) {
  return relayPublicPost(req, "/auth/admin/password/check", ["token"]);
}
