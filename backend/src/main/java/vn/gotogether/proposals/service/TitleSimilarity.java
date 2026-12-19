package vn.gotogether.proposals.service;

import java.text.Normalizer;
import java.util.Locale;

/** Cờ "Có thể trùng" (ADM-06, ADM-07). */
final class TitleSimilarity {

  /** Tên ngắn hơn mức này chỉ tính trùng khi giống hẳn, tránh báo nhầm "Ăn kem" với mọi món. */
  private static final int MIN_CONTAINED_LENGTH = 8;

  private TitleSimilarity() {}

  /** Giống nhau khi bỏ dấu, hoa thường, dấu câu; hoặc tên này nằm trọn từ trong tên kia. */
  static boolean similar(String first, String second) {
    String a = simplify(first);
    String b = simplify(second);
    if (a.isEmpty() || b.isEmpty()) {
      return false;
    }
    String shorter = a.length() <= b.length() ? a : b;
    String longer = shorter.equals(a) ? b : a;
    return shorter.equals(longer)
        || (shorter.length() >= MIN_CONTAINED_LENGTH
            && (" " + longer + " ").contains(" " + shorter + " "));
  }

  private static String simplify(String text) {
    return Normalizer.normalize(text.toLowerCase(Locale.ROOT), Normalizer.Form.NFD)
        .replaceAll("\\p{M}", "")
        .replace('đ', 'd')
        .replaceAll("[^\\p{L}\\p{N}]+", " ")
        .strip();
  }
}
