package vn.gotogether.auth.api;

/** Lý do phiên đăng nhập app bị hủy (cột {@code user_session.revoke_reason}). */
public enum SessionRevokeReason {
  /** Người dùng bấm đăng xuất (APP-42). */
  LOGOUT,
  /** Đổi mật khẩu ở APP-51: hủy phiên trên thiết bị khác (BR-05). */
  PASSWORD_CHANGED,
  /** Đặt lại mật khẩu ở APP-50: hủy mọi phiên (BR-06). */
  PASSWORD_RESET,
  /** Admin khóa tài khoản (ADM-16) hoặc chưa đủ tuổi (APP-05 BR-11). */
  ACCOUNT_LOCKED,
  /** Yêu cầu xóa tài khoản (APP-42 A3). */
  ACCOUNT_DELETED,
  /** Quá số ngày không hoạt động (APP-03 BR-09). */
  EXPIRED,
  /** Dự phòng cho cách đổi refresh token tạo dòng mới; hiện đổi tại chỗ nên chưa dùng. */
  ROTATED
}
