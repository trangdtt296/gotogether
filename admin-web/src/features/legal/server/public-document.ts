import { backendFetch } from "@/lib/bff/backend";
import type { Schema } from "@/lib/api/client";
import type { LegalDocumentType } from "@/features/legal/types";

export type PublicLegalDocument = Schema<"LegalDocumentResponse">;

export type PublicLegalResult =
  | { kind: "ok"; document: PublicLegalDocument }
  /** Chưa đăng phiên bản nào (ADM-26). */
  | { kind: "missing" }
  /** Không kết nối được / máy chủ lỗi. */
  | { kind: "error" };

/** Phiên bản đang hiệu lực, đọc ở server Next mỗi lần mở trang (bản mới có hiệu lực theo giờ). */
export async function loadPublicLegalDocument(type: LegalDocumentType): Promise<PublicLegalResult> {
  try {
    const res = await backendFetch(`/public/legal-documents/${type}`);
    if (res.status === 404) return { kind: "missing" };
    if (!res.ok) return { kind: "error" };
    return { kind: "ok", document: (await res.json()) as PublicLegalDocument };
  } catch {
    return { kind: "error" };
  }
}
