package vn.gotogether.auth.domain;

/** Cách tạo phiên đăng nhập (cột {@code user_session.login_method}). */
public enum LoginMethod {
  PASSWORD,
  GOOGLE,
  APPLE,
  /** Phiên tạo ngay khi hoàn tất đăng ký ở APP-52. */
  REGISTER
}
