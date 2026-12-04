import { AdminShell } from "@/components/layout/AdminShell/AdminShell";
import { requireSession } from "@/lib/auth/session";
import { SessionProvider } from "@/lib/auth/session-context";

/** Mọi trang quản trị: có phiên mới vào được; quyền từng màn kiểm tra bằng `requireScreen`. */
export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const session = await requireSession();
  return (
    <SessionProvider session={session}>
      <AdminShell>{children}</AdminShell>
    </SessionProvider>
  );
}
