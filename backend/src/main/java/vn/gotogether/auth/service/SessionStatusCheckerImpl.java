package vn.gotogether.auth.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.shared.security.AccountType;
import vn.gotogether.shared.security.SessionStatusChecker;

/**
 * Kiểm tra phiên của access token mỗi lần gọi API, để đăng xuất / hủy phiên có hiệu lực ngay. Phiên
 * admin ({@code admin_session}) làm ở KAN-32 (ADM-01 BR-05); trước đó chỉ dựa vào hạn access token.
 */
@Component
@RequiredArgsConstructor
class SessionStatusCheckerImpl implements SessionStatusChecker {

  private final AppSessionService appSessions;

  @Override
  public boolean isActive(AccountType type, long sessionId) {
    return switch (type) {
      case APP -> appSessions.isActive(sessionId);
      case ADMIN -> true; // TODO KAN-32: kiểm tra admin_session (8 giờ / 30 phút không thao tác)
    };
  }
}
