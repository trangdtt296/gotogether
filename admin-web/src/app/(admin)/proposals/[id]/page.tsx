// ADM-07 Duyệt đề xuất – docs/srs/ADM-07.md
import { notFound } from "next/navigation";
import { requireScreen } from "@/lib/auth/session";
import { ProposalReviewScreen } from "@/features/proposals/components/ProposalReviewScreen";

export default async function ProposalReviewPage({ params }: { params: Promise<{ id: string }> }) {
  await requireScreen("ADM-07");
  const id = Number((await params).id);
  if (!Number.isInteger(id)) notFound();
  return <ProposalReviewScreen id={id} />;
}
