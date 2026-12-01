package vn.gotogether.shared.security;

/**
 * Quy tắc mật khẩu, kiểm tra lại ở máy chủ dù app / web đã kiểm tra.
 *
 * <ul>
 *   <li>App (APP-52 BR-04, dùng chung APP-50, APP-51): 8–64 ký tự, có ít nhất 1 chữ cái và 1 chữ
 *       số, không chứa dấu cách. Được dùng chữ hoa và ký tự đặc biệt.
 *   <li>Web admin (ADM-01 BR-02, QĐ-69): 12–64 ký tự, có chữ hoa, chữ thường, số.
 * </ul>
 */
public final class PasswordPolicy {

  private PasswordPolicy() {}

  /** APP-52 BR-04, V-04 (MSG-52-05). */
  public static boolean isValidAppPassword(String password) {
    if (password == null) {
      return false;
    }
    int length = password.codePointCount(0, password.length());
    if (length < 8 || length > 64) {
      return false;
    }
    boolean hasLetter = false;
    boolean hasDigit = false;
    for (int cp : password.codePoints().toArray()) {
      if (Character.isWhitespace(cp) || Character.isSpaceChar(cp)) {
        return false;
      }
      hasLetter |= Character.isLetter(cp);
      hasDigit |= Character.isDigit(cp);
    }
    return hasLetter && hasDigit;
  }

  /** ADM-01 BR-02, QĐ-69. */
  public static boolean isValidAdminPassword(String password) {
    if (password == null) {
      return false;
    }
    int length = password.codePointCount(0, password.length());
    if (length < 12 || length > 64) {
      return false;
    }
    return password.codePoints().anyMatch(Character::isUpperCase)
        && password.codePoints().anyMatch(Character::isLowerCase)
        && password.codePoints().anyMatch(Character::isDigit);
  }
}
