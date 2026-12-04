package vn.gotogether.auth.domain;

/** Trạng thái tài khoản Web admin (cột {@code admin_account.status}, ADM-23). */
public enum AdminAccountStatus {
  /** Đã mời, chưa đặt mật khẩu từ email mời (A2 của ADM-01). */
  INVITED,
  ACTIVE,
  /** Bị Quản trị khóa ở ADM-23 (E3, V-03 của ADM-01). */
  LOCKED,
  DISABLED
}
