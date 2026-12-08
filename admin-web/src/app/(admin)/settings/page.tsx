// ADM-22 Tham số hệ thống – docs/srs/ADM-22.md
import { requireScreen } from "@/lib/auth/session";
import { SystemParameterScreen } from "@/features/settings/components/SystemParameterScreen";

export default async function SystemParameterPage() {
  await requireScreen("ADM-22");
  return <SystemParameterScreen />;
}
