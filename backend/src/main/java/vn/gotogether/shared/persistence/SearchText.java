package vn.gotogether.shared.persistence;

import java.text.Normalizer;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

/**
 * Tìm theo một phần chữ, không phân biệt hoa thường. Chữ nào trong từ khóa chưa gõ dấu thì ra cả
 * chữ có dấu ("thuy" ra "Thuỳ", "đăng" ra "Đặng"); chữ nào đã gõ dấu thì phải khớp đúng ("thuỳ"
 * không ra "Thuy", "Thuý"; "đ" không ra "d"), trừ hai kiểu đặt dấu của cùng một chữ ("thuỳ" và
 * "thùy").
 */
public final class SearchText {

  private static final Pattern ACCENT = Pattern.compile("[\\p{M}đĐ]");
  private static final Pattern REGEX_SPECIAL = Pattern.compile("[\\\\.^$|?*+()\\[\\]{}]");

  /** oa, oe, uy mang dấu thanh ở chữ đầu hoặc chữ sau. */
  private static final Pattern MOVABLE_TONE =
      Pattern.compile(
          "[òóỏõọ][ae]|o[àáảãạèéẻẽẹ]|[ùúủũụ]y|u[ỳýỷỹỵ]",
          Pattern.CASE_INSENSITIVE | Pattern.UNICODE_CASE);

  /** Chữ chưa có dấu thanh và các chữ nó tìm được: "ă" ra "ă", "ằ", "ắ"…; "a" ra thêm "â", "ấ"… */
  private static final Map<String, String> OPEN_LETTERS = openLetters();

  private static final Pattern OPEN_LETTER =
      Pattern.compile(
          MOVABLE_TONE.pattern() + "|[" + String.join("", OPEN_LETTERS.keySet()) + "]",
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
    return OPEN_LETTER
        .matcher(literal)
        .replaceAll(
            m -> {
              String open = OPEN_LETTERS.get(m.group().toLowerCase(Locale.ROOT));
              return open == null ? bothTonePositions(m.group()) : "[" + open + "]";
            });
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

  private static Map<String, String> openLetters() {
    Map<String, String> letters = new HashMap<>();
    for (String family : new String[] {"aăâ", "eê", "i", "oôơ", "uư", "y"}) {
      StringBuilder all = new StringBuilder();
      for (String letter : family.split("")) {
        String tones =
            Normalizer.normalize(
                letter + letter + "\u0300" + letter + "\u0301" + letter + "\u0309" + letter
                    + "\u0303" + letter + "\u0323",
                Normalizer.Form.NFC);
        letters.put(letter, tones);
        all.append(tones);
      }
      letters.put(family.substring(0, 1), all.toString());
    }
    letters.put("d", "dđ");
    return Map.copyOf(letters);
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
