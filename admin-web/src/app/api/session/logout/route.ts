import { NextResponse, type NextRequest } from "next/server";
import { clearSessionCookies, needsRefresh, refreshAdminToken } from "@/lib/auth/refresh";
import { ADMIN_REFRESH_COOKIE, ADMIN_TOKEN_COOKIE } from "@/lib/auth/session-config";
import { backendFetch, problem } from "@/lib/bff/backend";
import { isSameOrigin } from "@/lib/bff/forward";

/** Đăng xuất: hủy phiên ở backend rồi xóa cookie; backend lỗi vẫn xóa cookie ở trình duyệt. */
export const dynamic = "force-dynamic";

export async function POST(req: NextRequest) {
  if (!isSameOrigin(req)) {
    return problem(403, "ERR_FORBIDDEN", "Yêu cầu không đến từ trang quản trị.");
  }
  let token = req.cookies.get(ADMIN_TOKEN_COOKIE)?.value;
  const refreshToken = req.cookies.get(ADMIN_REFRESH_COOKIE)?.value;
  // Access token ngắn hạn có thể đã hết: đổi trước để hủy được đúng phiên ở backend
  if (token && refreshToken && needsRefresh(token)) {
    const renewed = await refreshAdminToken(refreshToken);
    if (renewed.status === "ok") token = renewed.accessToken;
  }
  if (token) {
    try {
      await backendFetch("/admin/session/logout", { method: "POST", token, req });
    } catch {
      // Không kết nối được: phiên tự hết hạn sau 30 phút không thao tác (BR-05)
    }
  }
  const res = new NextResponse(null, { status: 204 });
  clearSessionCookies(res);
  return res;
}
