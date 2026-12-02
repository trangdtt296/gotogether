package vn.gotogether.auth.domain;

/** Kết quả kiểm tra mã xác thực ứng dụng App Attest / Play Integrity (BR-13 của APP-03). */
public enum AttestationStatus {
  /** Mã hợp lệ: áp ngưỡng thất bại bình thường. */
  VALID,
  /**
   * Thiết bị không tạo được mã (không có Google Play services, iOS cũ): cho đăng nhập, ngưỡng giảm.
   */
  UNSUPPORTED,
  /** Mã không hợp lệ (root / jailbreak, máy ảo, app bị sửa): từ chối, MSG-03-11. */
  INVALID
}
