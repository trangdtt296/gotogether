package vn.gotogether.auth.service.login;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Bước cuối chung của mọi cách đăng nhập khi thông tin đã đúng: kiểm tra trạng thái tài khoản, khôi
 * phục nếu người dùng chọn, rồi tạo phiên (luồng chính bước 6, A8, E4 của APP-03).
 */
@Component
@RequiredArgsConstructor
class LoginFinisher {

  private final UserAccountApi users;
  private final AppSessionService sessions;
  private final SecurityEventLogger logger;
  private final Clock clock;

  /**
   * @param restore người dùng đã bấm "Khôi phục tài khoản" ở MSG-03-12 (AC-13)
   * @param resetFailures đưa bộ đếm sai mật khẩu về 0 (chỉ khi đăng nhập đúng mật khẩu, BR-05)
   */
  LoginOutcome finish(
      LoginAccount account,
      LoginMethod method,
      boolean restore,
      boolean resetFailures,
      boolean newAccount,
      LoginTrace trace) {
    Instant now = Instant.now(clock);
    boolean restored = false;
    switch (account.status()) {
      case LOCKED -> {
        // V-06, E4: bị Admin khóa (ADM-16)
        trace.log(SecurityEventType.LOGIN_ACCOUNT_LOCKED, account.id());
        throw new BusinessException(MsgCode.MSG_01_05, HttpStatus.FORBIDDEN);
      }
      case PENDING_DELETION -> {
        // V-11, BR-15, A8: hỏi khôi phục trước khi đăng nhập
        if (!restore) {
          trace.log(SecurityEventType.LOGIN_PENDING_DELETION, account.id());
          return LoginOutcome.pendingDeletion(account.deletionPurgeAfter());
        }
        users.cancelDeletion(account.id(), now);
        trace.log(SecurityEventType.ACCOUNT_RESTORED, account.id());
        restored = true;
      }
      case ACTIVE -> {
        // Đăng nhập bình thường
      }
      case DELETED -> throw new IllegalStateException("Tài khoản đã xóa không được tra ra");
    }
    users.markLoggedIn(account.id(), now, resetFailures);
    IssuedSession session = sessions.create(account.id(), method, trace.ctx().device());
    trace.log(
        method == LoginMethod.PASSWORD
            ? SecurityEventType.LOGIN_SUCCESS
            : SecurityEventType.SOCIAL_LOGIN_SUCCESS,
        account.id());
    return LoginOutcome.success(session, account.profileCompleted(), newAccount, restored);
  }

  /** Ngữ cảnh ghi nhật ký của một lần đăng nhập. */
  record LoginTrace(
      SecurityEventLogger logger,
      String identifier,
      LoginContext ctx,
      AttestationStatus attestation) {

    void log(SecurityEventType type, Long userId) {
      logger.log(type, userId, identifier, ctx, attestation);
    }
  }

  LoginTrace trace(String identifier, LoginContext ctx, AttestationStatus attestation) {
    return new LoginTrace(logger, identifier, ctx, attestation);
  }
}
