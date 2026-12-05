// ADM-26 trang công khai: Chính sách dữ liệu nhạy cảm – vị trí GPS, ảnh có khuôn mặt (QĐ-45)
import { PublicLegalPage } from "@/features/legal/components/PublicLegalPage";
import { PUBLIC_LEGAL_DOCUMENTS } from "@/features/legal/public-documents";

// Đọc phiên bản đang hiệu lực mỗi lần mở (bản mới có hiệu lực theo giờ)
export const dynamic = "force-dynamic";

export const metadata = { title: `${PUBLIC_LEGAL_DOCUMENTS.SENSITIVE_DATA.title} – GoTogether` };

export default function SensitiveDataPolicyPage() {
  return <PublicLegalPage type="SENSITIVE_DATA" />;
}
