// ADM-26 Điều khoản và chính sách – docs/srs/ADM-26.md
import { requireScreen } from "@/lib/auth/session";
import { LegalDocumentsScreen } from "@/features/legal/components/LegalDocumentsScreen";

export default async function LegalPage() {
  await requireScreen("ADM-26");
  return <LegalDocumentsScreen />;
}
