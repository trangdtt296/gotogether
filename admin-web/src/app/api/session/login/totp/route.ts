import type { NextRequest } from "next/server";
import { loginStep } from "@/features/auth/server/login-step";

/** ADM-01 BR-04, A2: mã xác thực 6 số → backend `/auth/admin/login/totp` (kèm vé trong cookie). */
export const dynamic = "force-dynamic";

export function POST(req: NextRequest) {
  return loginStep(req, "/auth/admin/login/totp", (input, challenge) => ({
    challengeToken: challenge ?? "",
    code: input.code,
  }));
}
