package vn.gotogether.auth.domain;

import java.util.Locale;

/**
 * Chuẩn hóa email trước khi kiểm tra trùng và khi tra tài khoản (QĐ-44, APP-49 BR-03).
 *
 * <ul>
 *   <li>Mọi email: bỏ khoảng trắng đầu, cuối; đổi chữ thường.
 *   <li>gmail.com / googlemail.com: bỏ mọi dấu chấm ở phần trước @, bỏ phần từ dấu + trở đi, coi
 *       googlemail.com là gmail.com.
 * </ul>
 *
 * Email hiển thị và email nhận mã vẫn là email người dùng đã nhập; chỉ cột {@code email_normalized}
 * dùng kết quả của lớp này.
 */
public final class EmailNormalizer {

  private static final String GMAIL = "gmail.com";
  private static final String GOOGLEMAIL = "googlemail.com";

  private EmailNormalizer() {}

  /**
   * Bỏ khoảng trắng đầu, cuối và đổi chữ thường (APP-49 BR-03, APP-03 BR-02, BR-03). Đây là email
   * hiển thị / nhận mã; tra trùng dùng {@link #normalize}.
   *
   * @return chuỗi đã làm sạch; đầu vào {@code null} thì trả chuỗi rỗng
   */
  public static String clean(String raw) {
    return raw == null ? "" : raw.strip().toLowerCase(Locale.ROOT);
  }

  /**
   * @return email đã chuẩn hóa, hoặc {@code null} nếu đầu vào {@code null}
   */
  public static String normalize(String email) {
    if (email == null) {
      return null;
    }
    String value = clean(email);
    int at = value.lastIndexOf('@');
    if (at <= 0 || at == value.length() - 1) {
      return value; // Không đúng định dạng: để phần kiểm tra định dạng báo lỗi
    }
    String local = value.substring(0, at);
    String domain = value.substring(at + 1);
    if (!GMAIL.equals(domain) && !GOOGLEMAIL.equals(domain)) {
      return value;
    }
    // QĐ-44
    int plus = local.indexOf('+');
    if (plus >= 0) {
      local = local.substring(0, plus);
    }
    local = local.replace(".", "");
    return local + "@" + GMAIL;
  }
}
