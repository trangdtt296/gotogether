import type { Schema } from "@/lib/api/client";
import type { Tone } from "@/components/ui";

export type LegalDocumentType = Schema<"LegalDocumentAdminResponse">["type"];
export type LegalDocumentOverview = Schema<"LegalDocumentAdminResponse">;
export type LegalDocumentVersion = Schema<"LegalDocumentVersionAdminResponse">;
export type LegalDocumentDraft = Schema<"LegalDocumentDraftAdminResponse">;
export type VersionStatus = LegalDocumentVersion["status"];

/**
 * Thanh tab "Chọn văn bản" (STT 1), mặc định văn bản đầu tiên. `slug` là đoạn đường dẫn của trang
 * soạn thảo (`/legal/{slug}/…`) và tham số `?doc=` của danh sách.
 */
export const LEGAL_DOCUMENTS: { type: LegalDocumentType; label: string; slug: string }[] = [
  {
    type: "TERMS_PRIVACY",
    label: "Điều khoản và Chính sách quyền riêng tư",
    slug: "terms-privacy",
  },
  { type: "SENSITIVE_DATA", label: "Chính sách dữ liệu nhạy cảm", slug: "sensitive-data" },
];

export const DEFAULT_LEGAL_DOCUMENT = {
  type: "TERMS_PRIVACY",
  label: "Điều khoản và Chính sách quyền riêng tư",
  slug: "terms-privacy",
} as const satisfies (typeof LEGAL_DOCUMENTS)[number];

export const legalDocumentBySlug = (slug: string | undefined) =>
  LEGAL_DOCUMENTS.find((d) => d.slug === slug);

export const legalDocumentByType = (type: LegalDocumentType) =>
  LEGAL_DOCUMENTS.find((d) => d.type === type) ?? DEFAULT_LEGAL_DOCUMENT;

/** Đường dẫn trong Web admin. */
export const legalPaths = {
  list: (slug: string) => `/legal?doc=${slug}`,
  newDraft: (slug: string) => `/legal/${slug}/new`,
  draft: (slug: string, draftId: number) => `/legal/${slug}/drafts/${draftId}`,
};

/** Trạng thái phiên bản theo wireframe ADM-26, thêm "Bản nháp" (luồng chính bước 1). */
export const VERSION_STATUS: Record<VersionStatus | "DRAFT", { label: string; tone: Tone }> = {
  DRAFT: { label: "Bản nháp", tone: "warning" },
  SCHEDULED: { label: "Đã lên lịch", tone: "info" },
  ACTIVE: { label: "Đang hiệu lực", tone: "success" },
  EXPIRED: { label: "Hết hiệu lực", tone: "neutral" },
};

/** Query key danh sách của một văn bản (bản nháp + phiên bản). */
export const legalQueryKey = (type: LegalDocumentType) =>
  ["admin", "legal-documents", type] as const;
