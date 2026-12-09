// ADM-04 Sửa nhiệm vụ
import { notFound } from "next/navigation";
import { requireScreen } from "@/lib/auth/session";
import { MissionEditorScreen } from "@/features/missions/components/MissionEditorScreen";

export default async function EditMissionPage({ params }: { params: Promise<{ id: string }> }) {
  await requireScreen("ADM-04");
  const { id } = await params;
  if (!/^\d+$/.test(id)) notFound();
  return <MissionEditorScreen missionId={Number(id)} />;
}
