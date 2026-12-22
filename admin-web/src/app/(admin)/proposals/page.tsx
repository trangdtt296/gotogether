// ADM-06 Hàng chờ đề xuất – docs/srs/ADM-06.md
import { requireScreen } from "@/lib/auth/session";
import { ProposalQueueScreen } from "@/features/proposals/components/ProposalQueueScreen";

export default async function ProposalQueuePage() {
  await requireScreen("ADM-06");
  return <ProposalQueueScreen />;
}
