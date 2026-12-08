// ADM-12 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function FinalsPage() {
  await requireScreen("ADM-12");
  return <DeferredScreen code="ADM-12" />;
}
