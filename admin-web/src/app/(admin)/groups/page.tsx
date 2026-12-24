// ADM-17 Nhóm – docs/srs/ADM-17.md
import { GroupScreen } from "@/features/groups/components/GroupScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function GroupsPage() {
  await requireScreen("ADM-17");
  return <GroupScreen />;
}
