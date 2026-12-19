// ADM-07 Duyệt đề xuất: khung tạm tới khi làm KAN-74
import { PageHeader } from "@/components/layout";
import { Card, EmptyState } from "@/components/ui";
import { requireScreen } from "@/lib/auth/session";

export default async function ProposalReviewPage() {
  await requireScreen("ADM-07");
  return (
    <>
      <PageHeader title="Duyệt đề xuất" />
      <Card>
        <EmptyState
          icon="star"
          title="Màn duyệt đề xuất chưa làm"
          description="Đang được phát triển (KAN-74)."
        />
      </Card>
    </>
  );
}
