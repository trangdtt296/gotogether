// ADM-09 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function VouchersPage() {
  await requireScreen("ADM-09");
  return <DeferredScreen code="ADM-09" />;
}
