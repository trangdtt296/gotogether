package vn.gotogether.settings.api;

/**
 * Khóa tham số hệ thống trong bảng {@code system_parameter} (ADM-22, QĐ-47). Chỉ khai báo khóa đã
 * có code dùng; thêm dần theo từng màn hình.
 */
public final class ParamKeys {

  /** Phiên đăng nhập app hết hạn sau số ngày không hoạt động (APP-03 BR-09, NFR-06). */
  public static final String AUTH_SESSION_IDLE_DAYS = "auth.session.idle_days";

  private ParamKeys() {}
}
