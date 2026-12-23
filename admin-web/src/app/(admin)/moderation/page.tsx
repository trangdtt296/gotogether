// ADM-15 Báo cáo vi phạm – docs/srs/ADM-15.md
import { ModerationScreen } from "@/features/moderation/components/ModerationScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function ModerationPage() {
  await requireScreen("ADM-15");
  return <ModerationScreen />;
}
