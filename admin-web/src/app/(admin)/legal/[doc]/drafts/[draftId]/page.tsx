// ADM-26 sửa bản nháp phiên bản mới – docs/srs/ADM-26.md
import { notFound } from "next/navigation";
import { requireScreen } from "@/lib/auth/session";
import { LegalDraftEditor } from "@/features/legal/components/LegalDraftEditor";
import { legalDocumentBySlug } from "@/features/legal/types";

export const metadata = { title: "Bản nháp – Điều khoản và chính sách" };

export default async function LegalDraftPage({
  params,
}: {
  params: Promise<{ doc: string; draftId: string }>;
}) {
  await requireScreen("ADM-26");
  const { doc, draftId } = await params;
  const document = legalDocumentBySlug(doc);
  const id = Number(draftId);
  if (!document || !Number.isSafeInteger(id) || id <= 0) notFound();
  return <LegalDraftEditor type={document.type} draftId={id} />;
}
