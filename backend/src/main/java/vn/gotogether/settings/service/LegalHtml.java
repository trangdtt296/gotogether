package vn.gotogether.settings.service;

import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Entities;
import org.jsoup.safety.Safelist;

/**
 * Nội dung HTML của Điều khoản / Chính sách (ADM-26): chỉ giữ thẻ của trình soạn thảo (đoạn, tiêu
 * đề 2–3, đậm, nghiêng, gạch chân, gạch ngang, danh sách, trích dẫn, đường kẻ, liên kết http /
 * https / mailto). Lọc ở máy chủ trước khi lưu, nên trang công khai hiện thẳng HTML đã lưu.
 */
final class LegalHtml {

  private static final Safelist SAFELIST =
      Safelist.none()
          .addTags(
              "p",
              "br",
              "h2",
              "h3",
              "strong",
              "em",
              "u",
              "s",
              "ul",
              "ol",
              "li",
              "blockquote",
              "hr",
              "a")
          .addAttributes("a", "href")
          .addProtocols("a", "href", "http", "https", "mailto")
          .addEnforcedAttribute("a", "target", "_blank")
          .addEnforcedAttribute("a", "rel", "noopener noreferrer");

  private static final Document.OutputSettings OUTPUT =
      new Document.OutputSettings().prettyPrint(false);

  private LegalHtml() {}

  /** Bỏ thẻ, thuộc tính, giao thức không được phép. */
  static String sanitize(String html) {
    if (html == null || html.isBlank()) {
      return "";
    }
    return Jsoup.clean(html, "", SAFELIST, OUTPUT).strip();
  }

  /** Không có chữ nào (vd chỉ có {@code <p></p>}): coi như chưa nhập nội dung (V-01). */
  static boolean isBlank(String html) {
    return html == null || Jsoup.parse(html).text().isBlank();
  }

  /**
   * Văn bản thường (phiên bản cũ) → HTML: mỗi đoạn cách nhau bằng dòng trống là một {@code <p>}.
   */
  static String fromText(String text) {
    if (text == null || text.isBlank()) {
      return "";
    }
    StringBuilder html = new StringBuilder();
    for (String paragraph : text.strip().split("\\R\\s*\\R")) {
      html.append("<p>")
          .append(Entities.escape(paragraph.strip()).replaceAll("\\R", "<br>"))
          .append("</p>");
    }
    return html.toString();
  }
}
