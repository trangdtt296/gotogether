import type { NextRequest } from "next/server";
import { forward } from "@/lib/bff/forward";

/** BFF: `/api/<đường dẫn backend>` → backend kèm token từ cookie httpOnly (xem `lib/bff/forward.ts`). */
type Context = { params: Promise<{ path: string[] }> };

export const dynamic = "force-dynamic";

async function handle(req: NextRequest, { params }: Context) {
  return forward(req, (await params).path);
}

export { handle as GET, handle as POST, handle as PUT, handle as PATCH, handle as DELETE };
