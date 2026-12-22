package vn.gotogether.shared.maintenance;

/** Loại dữ liệu trong “Dọn dữ liệu đến hạn” (ADM-22 BR-06, QĐ-82), theo thứ tự dọn. */
public enum DueDataKind {
  /** Tài khoản đã chờ xóa đủ 30 ngày (APP-42 BR-03). */
  ACCOUNTS,
  /** Nhật ký đăng nhập, mã OTP quá thời hạn lưu; phiên xác thực email hết hạn (NFR-06). */
  LOGS,
  /** Tọa độ check-in quá thời hạn lưu (NFR-06). */
  CHECKIN_LOCATIONS,
  /** Thông báo quá 90 ngày (APP-39 BR-02). */
  NOTIFICATIONS
}
