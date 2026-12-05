import styles from "./RichText.module.css";

export interface RichTextProps {
  /** HTML đã được máy chủ lọc (chỉ thẻ an toàn), hoặc văn bản thường khi `format="TEXT"`. */
  content: string;
  format?: "HTML" | "TEXT";
  className?: string;
}

/**
 * Hiện chữ có định dạng (design system · RichText): đoạn, tiêu đề, danh sách, trích dẫn, liên kết.
 * Chỉ dùng cho HTML máy chủ đã lọc (vd Điều khoản ADM-26), không đưa HTML người dùng nhập thẳng vào.
 */
export function RichText({ content, format = "HTML", className }: RichTextProps) {
  const cls = [styles.prose, className ?? ""].join(" ");
  if (format === "TEXT") {
    return <div className={[cls, styles.plain].join(" ")}>{content}</div>;
  }
  return <div className={cls} dangerouslySetInnerHTML={{ __html: content }} />;
}

/** Lớp CSS chữ có định dạng, dùng cho vùng soạn thảo để giống hệt lúc hiện. */
export const richTextClassName = styles.prose;
