// ADM-23 Tài khoản quản trị – docs/srs/ADM-23.md
import { requireScreen } from "@/lib/auth/session";
import { AdminAccountsScreen } from "@/features/admins/components/AdminAccountsScreen";

export default async function AdminAccountsPage() {
  await requireScreen("ADM-23");
  return <AdminAccountsScreen />;
}
