// ADM-26 Điều khoản và chính sách – docs/srs/ADM-26.md
import { requireScreen } from "@/lib/auth/session";
import { LegalDocumentsScreen } from "@/features/legal/components/LegalDocumentsScreen";
import { DEFAULT_LEGAL_DOCUMENT, legalDocumentBySlug } from "@/features/legal/types";

export default async function LegalPage({
  searchParams,
}: {
  searchParams: Promise<{ doc?: string }>;
}) {
  await requireScreen("ADM-26");
  // ?doc= giữ văn bản đang chọn (quay lại từ trang soạn thảo đúng tab)
  const { doc } = await searchParams;
  const document = legalDocumentBySlug(doc) ?? DEFAULT_LEGAL_DOCUMENT;
  return <LegalDocumentsScreen key={document.type} initialType={document.type} />;
}
