// ADM-10 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function SponsorReportsPage() {
  await requireScreen("ADM-10");
  return <DeferredScreen code="ADM-10" />;
}
