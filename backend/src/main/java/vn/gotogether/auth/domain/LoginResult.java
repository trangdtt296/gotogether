package vn.gotogether.auth.domain;

/** Kết quả đăng nhập không phải lỗi (APP-03). Trả cho app ở trường {@code result}. */
public enum LoginResult {
  /** Đăng nhập xong, có phiên. */
  SUCCESS,
  /** A8: tài khoản đang chờ xóa, hỏi khôi phục (MSG-03-12). Chưa có phiên. */
  PENDING_DELETION,
  /** A10: tạo tài khoản mới qua Google / Apple, cần đồng ý điều khoản (MSG-03-13). */
  CONSENT_REQUIRED
}
