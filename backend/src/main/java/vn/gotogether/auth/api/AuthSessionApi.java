package vn.gotogether.auth.api;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.service.AppSessionService;

/** Cho module khác hủy phiên đăng nhập app của một người dùng. */
@Service
@RequiredArgsConstructor
public class AuthSessionApi {

  private final AppSessionService sessions;

  /** Đăng xuất trên mọi thiết bị (APP-50 BR-06, khóa tài khoản, xóa tài khoản). */
  public int revokeAllAppSessions(long userId, SessionRevokeReason reason) {
    return sessions.revokeAll(userId, null, reason);
  }

  /** Email chuẩn hóa để tra cứu tài khoản (QĐ-43, QĐ-44). */
  public String normalizeEmail(String email) {
    return EmailNormalizer.normalize(email);
  }

  /** Đăng xuất trên các thiết bị khác, giữ phiên hiện tại (APP-51 BR-05). */
  public int revokeOtherAppSessions(long userId, long keepSessionId, SessionRevokeReason reason) {
    return sessions.revokeAll(userId, keepSessionId, reason);
  }
}
