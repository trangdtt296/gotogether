package vn.gotogether.shared.persistence;

import java.text.Normalizer;
import java.util.regex.Pattern;

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường. Từ khóa không dấu tìm được cả chữ có dấu
 * ("thuy" ra "Thuỳ"); từ khóa có dấu phải khớp đúng dấu ("thuỳ" không ra "Thuy", "Thuý").
 */
public final class SearchText {

  private static final Pattern ACCENT = Pattern.compile("[\\p{M}đĐ]");

  private SearchText() {}

  /** Mẫu cho {@code ILIKE}; ký tự {@code %}, {@code _}, {@code \} được tìm đúng nghĩa đen. */
  public static String contains(String keyword) {
    // NFC để chữ có dấu dạng tổ hợp và dạng rời (gõ trên macOS, iOS) đều khớp
    String text = Normalizer.normalize(keyword, Normalizer.Form.NFC);
    return "%" + text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
  }

  /** Điều kiện SQL so {@code column} với tham số {@code ?} lấy từ {@link #contains}. */
  public static String matches(String column, String keyword) {
    return matches(column, keyword, "?");
  }

  /**
   * @param column tên cột viết sẵn trong code, không nhận từ người dùng
   * @param param tham số đặt tên, ví dụ {@code :keyword}
   */
  public static String matches(String column, String keyword, String param) {
    return hasAccent(keyword)
        ? "normalize(" + column + ", NFC) ILIKE " + param
        : "unaccent(" + column + ") ILIKE unaccent(" + param + ")";
  }

  private static boolean hasAccent(String keyword) {
    return keyword != null
        && ACCENT.matcher(Normalizer.normalize(keyword, Normalizer.Form.NFD)).find();
  }
}
