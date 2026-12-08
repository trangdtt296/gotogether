// ADM-11 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function PremiumPage() {
  await requireScreen("ADM-11");
  return <DeferredScreen code="ADM-11" />;
}
