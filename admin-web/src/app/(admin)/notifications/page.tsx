// ADM-21 Thông báo đẩy – docs/srs/ADM-21.md
import { ManualPushScreen } from "@/features/notifications/components/ManualPushScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function NotificationsPage() {
  await requireScreen("ADM-21");
  return <ManualPushScreen />;
}
