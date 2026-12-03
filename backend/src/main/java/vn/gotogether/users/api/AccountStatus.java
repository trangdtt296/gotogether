package vn.gotogether.users.api;

/** Trạng thái tài khoản người chơi (cột {@code app_user.status}). */
public enum AccountStatus {
  ACTIVE,
  /** Bị Admin khóa (ADM-16) hoặc khóa do chưa đủ tuổi: đăng nhập báo MSG-01-05. */
  LOCKED,
  /** Đã yêu cầu xóa, còn trong 30 ngày chờ (BR-11 của APP-42, BR-15 của APP-03). */
  PENDING_DELETION,
  /** Đã xóa vĩnh viễn và ẩn danh hóa (QĐ-30): coi như không tồn tại. */
  DELETED
}
