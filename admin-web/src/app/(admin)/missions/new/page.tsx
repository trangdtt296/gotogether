// ADM-04 Tạo nhiệm vụ
import { requireScreen } from "@/lib/auth/session";
import { MissionEditorScreen } from "@/features/missions/components/MissionEditorScreen";

export default async function NewMissionPage() {
  await requireScreen("ADM-04");
  return <MissionEditorScreen />;
}
