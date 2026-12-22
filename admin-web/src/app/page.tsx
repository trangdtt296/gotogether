import { redirect } from "next/navigation";
import { getAdminSession } from "@/lib/auth/session";
import { DEFAULT_SCREEN_HREF } from "@/lib/navigation";

/** Mở địa chỉ gốc: đã đăng nhập thì vào màn mặc định theo vai trò (ADM-01 BR-06), chưa thì ADM-01. */
export default async function Home() {
  const session = await getAdminSession();
  redirect(session ? DEFAULT_SCREEN_HREF[session.role] : "/login");
}
