// ADM-16 Người dùng – docs/srs/ADM-16.md
import { UserScreen } from "@/features/users/components/UserScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function UsersPage() {
  await requireScreen("ADM-16");
  return <UserScreen />;
}
