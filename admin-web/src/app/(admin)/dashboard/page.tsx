// ADM-02 Dashboard – docs/srs/ADM-02.md
import { DashboardScreen } from "@/features/dashboard/components/DashboardScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function DashboardPage() {
  await requireScreen("ADM-02");
  return <DashboardScreen />;
}
