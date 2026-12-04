import type { Schema } from "@/lib/api/client";
import type { Tone } from "@/components/ui";

export type LegalDocumentType = Schema<"LegalDocumentAdminResponse">["type"];
export type LegalDocumentOverview = Schema<"LegalDocumentAdminResponse">;
export type LegalDocumentVersion = Schema<"LegalDocumentVersionAdminResponse">;
export type VersionStatus = LegalDocumentVersion["status"];

/** Thanh tab "Chọn văn bản" (STT 1), mặc định văn bản đầu tiên. */
export const LEGAL_DOCUMENTS: { type: LegalDocumentType; label: string }[] = [
  { type: "TERMS_PRIVACY", label: "Điều khoản và Chính sách quyền riêng tư" },
  { type: "SENSITIVE_DATA", label: "Chính sách dữ liệu nhạy cảm" },
];

/** Trạng thái phiên bản theo wireframe ADM-26. */
export const VERSION_STATUS: Record<VersionStatus, { label: string; tone: Tone }> = {
  SCHEDULED: { label: "Đã lên lịch", tone: "info" },
  ACTIVE: { label: "Đang hiệu lực", tone: "success" },
  EXPIRED: { label: "Hết hiệu lực", tone: "neutral" },
};
