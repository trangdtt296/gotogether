// ADM-04 Tạo / sửa nhiệm vụ – chưa làm, xem docs/srs/ADM-04.md
import { requireScreen } from "@/lib/auth/session";
import { MissionFormPlaceholder } from "@/features/missions/components/MissionFormPlaceholder";

export default async function NewMissionPage() {
  await requireScreen("ADM-04");
  return <MissionFormPlaceholder title="Tạo nhiệm vụ" />;
}
