// ADM-13 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function OrdersPage() {
  await requireScreen("ADM-13");
  return <DeferredScreen code="ADM-13" />;
}
