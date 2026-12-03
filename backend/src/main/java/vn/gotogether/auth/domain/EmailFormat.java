package vn.gotogether.auth.domain;

import java.util.regex.Pattern;

/**
 * Kiểm tra định dạng email dạng ten@tenmien.duoi, tối đa 100 ký tự (V-04, BR-03 của APP-49, QĐ-73).
 */
public final class EmailFormat {

  public static final int MAX_LENGTH = 100;

  // Phần trước @: chữ, số và . _ % + - ' ; tên miền: các nhãn chữ số / gạch nối, đuôi ≥ 2 chữ cái
  private static final Pattern PATTERN =
      Pattern.compile(
          "^[a-z0-9._%+'-]+@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\\.)+[a-z]{2,}$",
          Pattern.CASE_INSENSITIVE);

  private EmailFormat() {}

  /**
   * @param email email đã bỏ khoảng trắng đầu, cuối
   */
  public static boolean isValid(String email) {
    return email != null
        && email.length() <= MAX_LENGTH
        && PATTERN.matcher(email).matches()
        && !email.startsWith(".")
        && !email.contains("..")
        && !email.contains(".@");
  }
}
