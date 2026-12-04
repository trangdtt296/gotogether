package vn.gotogether.auth.domain;

/** Mục đích link đặt mật khẩu (cột {@code admin_password_token.purpose}). */
public enum AdminPasswordTokenPurpose {
  /** Link mời của ADM-23, hạn 24 giờ (A2 của ADM-01). */
  INVITE,
  /** Link quên mật khẩu, hạn 30 phút (A1 của ADM-01). */
  RESET
}
