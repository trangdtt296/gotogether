import type { NextRequest } from "next/server";
import { loginStep } from "@/features/auth/server/login-step";

/** ADM-01 AC-01: Email + Mật khẩu → backend `/auth/admin/login`. */
export const dynamic = "force-dynamic";

export function POST(req: NextRequest) {
  return loginStep(req, "/auth/admin/login", (input) => ({
    email: input.email,
    password: input.password,
  }));
}
