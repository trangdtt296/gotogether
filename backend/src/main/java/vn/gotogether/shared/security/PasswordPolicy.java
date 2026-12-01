package vn.gotogether.shared.security;

/**
 * Quy tắc mật khẩu chung cho người chơi (APP-52 BR-04, dùng chung APP-50, APP-51) và quản trị
 * (ADM-01 BR-02), theo QĐ-70. Máy chủ kiểm tra lại dù app / web đã kiểm tra.
 *
 * <ul>
 *   <li>8–20 ký tự, không chứa dấu cách.
 *   <li>Có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt (không phải chữ cái, chữ
 *       số; chữ có dấu tính là chữ cái).
 * </ul>
 */
public final class PasswordPolicy {

  public static final int MIN_LENGTH = 8;
  public static final int MAX_LENGTH = 20;

  private PasswordPolicy() {}

  /** APP-52 BR-04 / V-04 (MSG-52-05), APP-50 BR-01, APP-51 BR-02, ADM-01 BR-02 – QĐ-70. */
  public static boolean isValid(String password) {
    if (password == null) {
      return false;
    }
    int length = password.codePointCount(0, password.length());
    if (length < MIN_LENGTH || length > MAX_LENGTH) {
      return false;
    }
    boolean upper = false;
    boolean lower = false;
    boolean digit = false;
    boolean special = false;
    for (int cp : password.codePoints().toArray()) {
      if (Character.isWhitespace(cp) || Character.isSpaceChar(cp)) {
        return false;
      }
      if (Character.isUpperCase(cp)) {
        upper = true;
      } else if (Character.isLowerCase(cp)) {
        lower = true;
      } else if (Character.isDigit(cp)) {
        digit = true;
      } else if (!Character.isLetter(cp)) {
        special = true;
      }
    }
    return upper && lower && digit && special;
  }
}
