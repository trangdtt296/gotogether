/**
 * Nội dung văn bản ADM-26: phiên bản mới soạn bằng trình soạn thảo có định dạng (HTML, máy chủ lọc),
 * phiên bản cũ là văn bản thường (TEXT).
 */

const escapeHtml = (text: string) =>
  text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

/** Văn bản thường → HTML: mỗi đoạn cách nhau bằng dòng trống là một `<p>` (như máy chủ). */
export function textToHtml(text: string): string {
  const trimmed = text.trim();
  if (trimmed === "") return "";
  return trimmed
    .split(/\r?\n\s*\r?\n/)
    .map((p) => `<p>${escapeHtml(p.trim()).replace(/\r?\n/g, "<br>")}</p>`)
    .join("");
}

/** Nội dung để mở trong trình soạn thảo. */
export const toEditorHtml = (content: string, format: "TEXT" | "HTML") =>
  format === "TEXT" ? textToHtml(content) : content;

/** Có chữ thật (không chỉ thẻ rỗng / khoảng trắng): V-01 "có nội dung". */
export function htmlHasText(html: string): boolean {
  return (
    html
      .replace(/<[^>]*>/g, "")
      .replace(/&nbsp;|&#160;/g, " ")
      .trim() !== ""
  );
}
