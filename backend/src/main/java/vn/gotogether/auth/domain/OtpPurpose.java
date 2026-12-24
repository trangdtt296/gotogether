package vn.gotogether.auth.domain;

/**
 * Mục đích của mã OTP email (BR-01 của APP-04): mã của mục đích này không dùng cho mục đích kia.
 */
public enum OtpPurpose {
  /** Xác thực email đăng ký (APP-49 → APP-04 luồng 1). */
  REGISTER,
  /** Đặt lại mật khẩu (APP-48 → APP-04 luồng 2). */
  RESET_PASSWORD,
  DELETE_ACCOUNT,
  /** Yêu cầu bản sao dữ liệu cá nhân (ADM-24 A2). */
  EXPORT_DATA
}
