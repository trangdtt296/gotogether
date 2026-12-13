package vn.gotogether.shared.web;

/**
 * Tiền tố đường dẫn API (sau context-path {@code /api/v1}).
 *
 * <ul>
 *   <li>{@link #APP} – app Flutter (APP-xx), cần JWT người dùng
 *   <li>{@link #ADMIN} – Web admin (ADM-xx), cần JWT admin + vai trò
 *   <li>{@link #PUBLIC} – không cần đăng nhập (health, ADM-24)
 *   <li>{@link #AUTH} – đăng nhập, OTP, quên mật khẩu
 * </ul>
 */
public final class ApiPaths {

  public static final String APP = "/app";
  public static final String ADMIN = "/admin";
  public static final String PUBLIC = "/public";
  public static final String AUTH = "/auth";

  /** Ảnh công khai phát từ thư mục local ở máy dev ({@code LocalFileController}). */
  public static final String PUBLIC_FILES = PUBLIC + "/files";

  private ApiPaths() {}
}
