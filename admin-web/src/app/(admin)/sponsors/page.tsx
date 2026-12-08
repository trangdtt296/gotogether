// ADM-08 – phát triển sau, mới có trang giữ chỗ
import { DeferredScreen } from "@/components/layout/DeferredScreen/DeferredScreen";
import { requireScreen } from "@/lib/auth/session";

export default async function SponsorsPage() {
  await requireScreen("ADM-08");
  return <DeferredScreen code="ADM-08" />;
}
