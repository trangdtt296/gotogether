package vn.gotogether.shared.persistence;

import java.text.Normalizer;

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường và dấu tiếng Việt: "thuy" tìm được "Thuỳ". Câu
 * SQL bọc {@code unaccent()} cả hai phía: {@code unaccent(cột) ILIKE unaccent(?)}.
 */
public final class SearchText {

  private SearchText() {}

  /** Mẫu cho {@code ILIKE}; ký tự {@code %}, {@code _}, {@code \} được tìm đúng nghĩa đen. */
  public static String contains(String keyword) {
    // NFC để chữ có dấu dạng tổ hợp và dạng rời (gõ trên macOS, iOS) đều khớp
    String text = Normalizer.normalize(keyword, Normalizer.Form.NFC);
    return "%" + text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
  }
}
