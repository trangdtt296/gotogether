// ADM-26 soạn phiên bản mới (luồng chính bước 2–3) – docs/srs/ADM-26.md
import { notFound } from "next/navigation";
import { requireScreen } from "@/lib/auth/session";
import { LegalDraftEditor } from "@/features/legal/components/LegalDraftEditor";
import { legalDocumentBySlug } from "@/features/legal/types";

export const metadata = { title: "Phiên bản mới – Điều khoản và chính sách" };

export default async function NewLegalVersionPage({
  params,
}: {
  params: Promise<{ doc: string }>;
}) {
  await requireScreen("ADM-26");
  const document = legalDocumentBySlug((await params).doc);
  if (!document) notFound();
  return <LegalDraftEditor type={document.type} />;
}
