package vn.gotogether.auth.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.shared.security.AccountType;
import vn.gotogether.shared.security.SessionStatusChecker;

/**
 * Kiểm tra phiên của access token mỗi lần gọi API, để đăng xuất / hủy phiên có hiệu lực ngay. Phiên
 * admin còn kiểm tra 8 giờ / 30 phút không thao tác (ADM-01 BR-05).
 */
@Component
@RequiredArgsConstructor
class SessionStatusCheckerImpl implements SessionStatusChecker {

  private final AppSessionService appSessions;
  private final AdminSessionService adminSessions;

  @Override
  public boolean isActive(AccountType type, long sessionId) {
    return switch (type) {
      case APP -> appSessions.isActive(sessionId);
      case ADMIN -> adminSessions.checkAndTouch(sessionId);
    };
  }
}
