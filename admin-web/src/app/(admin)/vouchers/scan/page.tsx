// ADM-09 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function VoucherScanPage() {
  await requireScreen("ADM-09");
  return <DeferredScreen code="ADM-09" />;
}
