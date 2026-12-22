import type { NextRequest } from "next/server";
import { relayPublicPost } from "@/features/auth/server/relay-public";

/** ADM-01 A1: quên mật khẩu → backend `/auth/admin/password/forgot`. */
export const dynamic = "force-dynamic";

export function POST(req: NextRequest) {
  return relayPublicPost(req, "/auth/admin/password/forgot", ["email"]);
}
