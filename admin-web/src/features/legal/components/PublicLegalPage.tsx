import Link from "next/link";
import { Logo, RichText } from "@/components/ui";
import { COMMON_MSG, requireMsg } from "@/lib/messages";
import { formatVnDate } from "@/features/legal/effective-time";
import { PUBLIC_LEGAL_DOCUMENTS } from "@/features/legal/public-documents";
import { loadPublicLegalDocument } from "@/features/legal/server/public-document";
import type { LegalDocumentType } from "@/features/legal/types";
import styles from "./public-legal.module.css";

/**
 * Trang công khai đọc Điều khoản / Chính sách đang hiệu lực (ADM-26, QĐ-45). App mở trang này bằng
 * trình duyệt trong app; không cần đăng nhập. Đầu trang ghi ngày cập nhật (= ngày hiệu lực).
 */
export async function PublicLegalPage({ type }: { type: LegalDocumentType }) {
  const meta = PUBLIC_LEGAL_DOCUMENTS[type];
  const result = await loadPublicLegalDocument(type);
  const others = (Object.keys(PUBLIC_LEGAL_DOCUMENTS) as LegalDocumentType[]).filter(
    (t) => t !== type,
  );

  return (
    <main className={styles.page}>
      <header className={styles.brand}>
        <Logo size={32} />
      </header>
      <article className={styles.card}>
        <h1 className={styles.title}>{meta.title}</h1>
        {result.kind === "ok" && (
          <>
            <p className={styles.updated}>
              Cập nhật ngày {formatVnDate(result.document.effectiveAt)}
            </p>
            <RichText
              className={styles.content}
              content={result.document.content}
              format={result.document.contentFormat}
            />
          </>
        )}
        {result.kind === "missing" && (
          <p className={styles.notice}>Văn bản đang được cập nhật. Bạn quay lại sau nhé.</p>
        )}
        {result.kind === "error" && (
          <p className={styles.notice} role="alert">
            {requireMsg(COMMON_MSG.serverBusy).body}
          </p>
        )}
      </article>
      <nav className={styles.related} aria-label="Văn bản liên quan">
        {others.map((t) => (
          <Link key={t} href={PUBLIC_LEGAL_DOCUMENTS[t].path}>
            {PUBLIC_LEGAL_DOCUMENTS[t].title}
          </Link>
        ))}
      </nav>
    </main>
  );
}
