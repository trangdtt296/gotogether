// ADM-26 trang công khai: Điều khoản sử dụng và Chính sách quyền riêng tư (QĐ-45)
import { PublicLegalPage } from "@/features/legal/components/PublicLegalPage";
import { PUBLIC_LEGAL_DOCUMENTS } from "@/features/legal/public-documents";

// Đọc phiên bản đang hiệu lực mỗi lần mở (bản mới có hiệu lực theo giờ)
export const dynamic = "force-dynamic";

export const metadata = { title: `${PUBLIC_LEGAL_DOCUMENTS.TERMS_PRIVACY.title} – GoTogether` };

export default function TermsPage() {
  return <PublicLegalPage type="TERMS_PRIVACY" />;
}
