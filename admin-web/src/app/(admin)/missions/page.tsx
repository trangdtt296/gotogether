// ADM-03 Kho nhiệm vụ – docs/srs/ADM-03.md
import { requireScreen } from "@/lib/auth/session";
import { MissionLibraryScreen } from "@/features/missions/components/MissionLibraryScreen";

export default async function MissionLibraryPage() {
  await requireScreen("ADM-03");
  return <MissionLibraryScreen />;
}
