package vn.gotogether.shared.security;

/**
 * Kiểm tra phiên đăng nhập (claim {@code sid} của access token) còn hiệu lực. Module auth cài đặt.
 * Nhờ đó đăng xuất, đăng xuất mọi thiết bị (APP-50 BR-06, APP-51 BR-05) và khóa tài khoản có hiệu
 * lực ngay, không chờ access token hết hạn.
 */
public interface SessionStatusChecker {

  boolean isActive(AccountType type, long sessionId);
}
