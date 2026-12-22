package vn.gotogether.auth.domain;

import java.util.regex.Pattern;

/**
 * Quy tắc định dạng tên đăng nhập (APP-52 BR-02, V-02): 4–20 ký tự, chỉ gồm chữ thường a–z, chữ số
 * 0–9 và dấu gạch dưới _. Máy chủ kiểm tra lại dù app đã tự đổi chữ thường và loại ký tự lạ.
 */
public final class UsernamePolicy {

  public static final int MIN_LENGTH = 4;
  public static final int MAX_LENGTH = 20;

  private static final Pattern FORMAT = Pattern.compile("[a-z0-9_]{4,20}");

  private UsernamePolicy() {}

  /** APP-52 BR-02 / V-02 (MSG-52-02). */
  public static boolean isValid(String username) {
    return username != null && FORMAT.matcher(username).matches();
  }
}
