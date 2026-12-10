// ADM-05 Lịch phát hành tuần – docs/srs/ADM-05.md
import { requireScreen } from "@/lib/auth/session";
import { ScheduleScreen } from "@/features/schedule/components/ScheduleScreen";

export default async function SchedulePage() {
  await requireScreen("ADM-05");
  return <ScheduleScreen />;
}
