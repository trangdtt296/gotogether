// ADM-01 Đăng nhập Web admin – docs/srs/ADM-01.md
import { redirect } from "next/navigation";
import { BackendStatus } from "@/features/system-status/components/BackendStatus";
import { LoginForm } from "@/features/auth/components/LoginForm";
import { getAdminSession } from "@/lib/auth/session";
import { safeNextPath } from "@/lib/auth/session-config";
import { isDev } from "@/lib/env";
import { DEFAULT_SCREEN_HREF } from "@/lib/navigation";

export const metadata = { title: "Đăng nhập – GoTogether Admin" };

type Props = { searchParams: Promise<{ next?: string | string[] }> };

export default async function LoginPage({ searchParams }: Props) {
  const raw = (await searchParams).next;
  const next = safeNextPath(Array.isArray(raw) ? raw[0] : raw) ?? undefined;
  // Đã có phiên còn hiệu lực thì vào thẳng trang đang mở / màn mặc định (BR-06)
  const session = await getAdminSession();
  if (session) redirect(next ?? DEFAULT_SCREEN_HREF[session.role]);
  return <LoginForm next={next}>{isDev && <BackendStatus />}</LoginForm>;
}
