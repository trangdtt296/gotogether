import type { LegalDocumentType } from "@/features/legal/types";

/**
 * Trang công khai của từng văn bản (QĐ-45): app mở bằng trình duyệt trong app (APP-49, APP-03
 * AC-08, APP-42), store (App Store, Google Play) dùng làm link Chính sách quyền riêng tư.
 * Đường dẫn phải khớp `LegalDocumentType.webPath` của app mobile.
 */
export const PUBLIC_LEGAL_DOCUMENTS: Record<LegalDocumentType, { path: string; title: string }> = {
  TERMS_PRIVACY: { path: "/terms", title: "Điều khoản sử dụng và Chính sách quyền riêng tư" },
  SENSITIVE_DATA: { path: "/sensitive-data-policy", title: "Chính sách dữ liệu nhạy cảm" },
};
