// ADM-14 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function TicketScanPage() {
  await requireScreen("ADM-14");
  return <DeferredScreen code="ADM-14" />;
}
