package vn.gotogether.users.service;

import java.security.SecureRandom;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.function.Predicate;
import java.util.random.RandomGenerator;

/**
 * Tự tạo tên đăng nhập cho tài khoản Google / Apple (BR-07 của APP-03).
 *
 * <ul>
 *   <li>Lấy phần trước @ của email, chữ thường, chỉ giữ a–z, 0–9, _ (bỏ dấu chấm và ký tự không hợp
 *       lệ theo BR-02 của APP-52), cắt còn tối đa 16 ký tự.
 *   <li>Email ẩn của Apple (…@privaterelay.appleid.com), phần còn lại quá ngắn (dưới 4 ký tự) hoặc
 *       là tên dành riêng: dùng "user" + 6 số ngẫu nhiên.
 *   <li>Trùng tên đã có: thêm số ngẫu nhiên ở cuối (tổng không quá 20 ký tự).
 * </ul>
 */
final class UsernameGenerator {

  static final String APPLE_RELAY_DOMAIN = "privaterelay.appleid.com";
  private static final int BASE_MAX = 16;
  private static final int SUGGEST_BASE_MAX = 15;
  private static final int MIN_LENGTH = 4;
  private static final int MAX_ATTEMPTS = 20;

  private final RandomGenerator random;

  UsernameGenerator() {
    this(new SecureRandom());
  }

  UsernameGenerator(RandomGenerator random) {
    this.random = random;
  }

  /**
   * @param email email Google / Apple trả về (có thể null)
   * @param isTaken tên đã có người dùng hoặc nằm trong danh sách dành riêng
   */
  String generate(String email, Predicate<String> isTaken) {
    String base = baseFrom(email);
    if (base != null && !isTaken.test(base)) {
      return base;
    }
    for (int i = 0; i < MAX_ATTEMPTS; i++) {
      // Phần gốc tối đa 16 ký tự + 4 số = tối đa 20 ký tự (BR-02 của APP-52)
      String candidate = base == null ? "user" + digits(6) : base + digits(4);
      if (!isTaken.test(candidate)) {
        return candidate;
      }
    }
    throw new IllegalStateException("Không tạo được tên đăng nhập");
  }

  /**
   * Gợi ý tên còn trống khi tên người dùng nhập bị trùng (A1 của APP-52): giữ phần đầu tên, thêm
   * "_" và 2–4 số ngẫu nhiên (vd minhanh → minhanh_2005).
   */
  List<String> suggest(String username, int count, Predicate<String> isTaken) {
    String base =
        username.length() > SUGGEST_BASE_MAX ? username.substring(0, SUGGEST_BASE_MAX) : username;
    Set<String> result = new LinkedHashSet<>();
    for (int i = 0; i < MAX_ATTEMPTS * count && result.size() < count; i++) {
      // Phần gốc tối đa 15 ký tự + "_" + 4 số = tối đa 20 ký tự (BR-02 của APP-52)
      String candidate = base + "_" + digits(2 + random.nextInt(3));
      if (candidate.length() >= MIN_LENGTH && !isTaken.test(candidate)) {
        result.add(candidate);
      }
    }
    return List.copyOf(result);
  }

  /** Phần trước @ đã làm sạch; null nếu là email ẩn Apple hoặc quá ngắn. */
  static String baseFrom(String email) {
    if (email == null) {
      return null;
    }
    String value = email.strip().toLowerCase(Locale.ROOT);
    int at = value.lastIndexOf('@');
    if (at <= 0 || value.endsWith("@" + APPLE_RELAY_DOMAIN)) {
      return null;
    }
    String cleaned = value.substring(0, at).replaceAll("[^a-z0-9_]", "");
    if (cleaned.length() > BASE_MAX) {
      cleaned = cleaned.substring(0, BASE_MAX);
    }
    return cleaned.length() < MIN_LENGTH ? null : cleaned;
  }

  private String digits(int count) {
    StringBuilder sb = new StringBuilder(count);
    for (int i = 0; i < count; i++) {
      sb.append(random.nextInt(10));
    }
    return sb.toString();
  }
}
