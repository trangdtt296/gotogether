package vn.gotogether.shared.persistence;

import java.text.Normalizer;
import java.util.regex.Pattern;

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường. Từ khóa không dấu tìm được cả chữ có dấu
 * ("thuy" ra "Thuỳ"); từ khóa có dấu phải khớp đúng dấu ("thuỳ" không ra "Thuy", "Thuý"), trừ hai
 * kiểu đặt dấu của cùng một chữ ("thuỳ" và "thùy", "hoà" và "hòa").
 */
public final class SearchText {

  private static final Pattern ACCENT = Pattern.compile("[\\p{M}đĐ]");
  private static final Pattern REGEX_SPECIAL = Pattern.compile("[\\\\.^$|?*+()\\[\\]{}]");

  /** oa, oe, uy mang dấu thanh ở chữ đầu hoặc chữ sau. */
  private static final Pattern MOVABLE_TONE =
      Pattern.compile(
          "[òóỏõọ][ae]|o[àáảãạèéẻẽẹ]|[ùúủũụ]y|u[ỳýỷỹỵ]",
          Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE);

  private SearchText() {}

  /** Tham số đi cùng {@link #matches}; ký tự đặc biệt trong từ khóa được tìm đúng nghĩa đen. */
  public static String pattern(String keyword) {
    // NFC để chữ có dấu dạng tổ hợp và dạng rời (gõ trên macOS, iOS) đều khớp
    String text = Normalizer.normalize(keyword, Normalizer.Form.NFC);
    if (!hasAccent(keyword)) {
      return "%" + text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
    }
    String literal = REGEX_SPECIAL.matcher(text).replaceAll("\\\\$0");
    return MOVABLE_TONE.matcher(literal).replaceAll(m -> bothTonePositions(m.group()));
  }

  /** Điều kiện SQL so {@code column} với tham số {@code ?} lấy từ {@link #pattern}. */
  public static String matches(String column, String keyword) {
    return matches(column, keyword, "?");
  }

  /**
   * @param column tên cột viết sẵn trong code, không nhận từ người dùng
   * @param param tham số đặt tên, ví dụ {@code :keyword}
   */
  public static String matches(String column, String keyword, String param) {
    return hasAccent(keyword)
        ? "normalize(" + column + ", NFC) ~* " + param
        : "unaccent(" + column + ") ILIKE unaccent(" + param + ")";
  }

  private static boolean hasAccent(String keyword) {
    return keyword != null
        && ACCENT.matcher(Normalizer.normalize(keyword, Normalizer.Form.NFD)).find();
  }

  /** "uỳ" hoặc "ùy" thành {@code (?:ùy|uỳ)}. */
  private static String bothTonePositions(String pair) {
    String decomposed = Normalizer.normalize(pair, Normalizer.Form.NFD);
    String letters = decomposed.replaceAll("\\p{M}", "");
    String tone = decomposed.replaceAll("\\P{M}", "");
    String variants = letters.charAt(0) + tone + letters.charAt(1) + "|" + letters + tone;
    return "(?:" + Normalizer.normalize(variants, Normalizer.Form.NFC) + ")";
  }
}
