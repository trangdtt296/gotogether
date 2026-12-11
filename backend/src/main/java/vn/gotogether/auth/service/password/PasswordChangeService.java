package vn.gotogether.auth.service.password;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.PasswordPolicy;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.login.LockAlertNotifier;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.password.PasswordChangedNotifier.PasswordChanged;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Đổi mật khẩu khi đang đăng nhập (APP-51). Nhập sai mật khẩu hiện tại tính vào bộ đếm sai mật khẩu
 * chung với đăng nhập (BR-04, BR-05 của APP-03); thiết bị đang dùng không bị đăng xuất.
 */
@Service
@RequiredArgsConstructor
public class PasswordChangeService {

  /** Tên chỗ trống trong nội dung MSG-51-01 (msg-catalog). */
  private static final String MSG_51_01_FIELD =
      "mật khẩu hiện tại / mật khẩu mới / xác nhận mật khẩu mới";

  private final UserAccountApi users;
  private final AppSessionService appSessions;
  private final PasswordEncoder passwordEncoder;
  private final SystemParameterApi params;
  private final SecurityEventLogger securityEvents;
  private final LockAlertNotifier lockAlert;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /**
   * AC-04, luồng chính bước 6, 7. Lần nhập sai vẫn được lưu vào bộ đếm dù trả lỗi, nên giao dịch
   * không rollback khi ném {@link BusinessException}.
   *
   * @return phiên mới của thiết bị hiện tại (BR-05)
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public IssuedSession change(
      long userId, long sessionId, String current, String password, LoginContext ctx) {
    // V-01 (kiểm tra lại ở máy chủ)
    if (current == null || current.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_51_01).param(MSG_51_01_FIELD, "mật khẩu hiện tại");
    }
    if (password == null || password.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_51_01).param(MSG_51_01_FIELD, "mật khẩu mới");
    }
    // V-02: BR-02 (QĐ-70)
    if (!PasswordPolicy.isValid(password)) {
      throw new BusinessException(MsgCode.MSG_51_02);
    }

    LoginAccount account =
        users
            .lockById(userId)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
    // BR-01: chỉ tài khoản có mật khẩu (tài khoản chưa có mật khẩu dùng "Tạo mật khẩu", APP-48)
    if (account.passwordHash() == null) {
      throw new ApiException(ErrorCode.CONFLICT, "Tài khoản chưa có mật khẩu.");
    }

    int maxFailures = params.getInt(ParamKey.AUTH_PASSWORD_MAX_FAILURES);
    int lockMinutes = params.getInt(ParamKey.AUTH_PASSWORD_LOCK_MINUTES);
    Instant now = Instant.now(clock);
    int failed = account.failedPasswordCount();
    Instant lockedUntil = account.passwordLockedUntil();
    if (lockedUntil != null) {
      if (lockedUntil.isAfter(now)) {
        // V-05, E3: đang khóa tạm thì không đổi được, kể cả khi nhập đúng
        throw locked(maxFailures, minutesUntil(lockedUntil, now));
      }
      // BR-05 của APP-03: hết thời gian khóa thì tự mở khóa, bộ đếm về 0
      failed = 0;
      users.updatePasswordFailures(account.id(), 0, null);
    }

    // V-06, E2, BR-04: sai mật khẩu hiện tại tính vào bộ đếm chung
    if (!passwordEncoder.matches(current, account.passwordHash())) {
      failed++;
      securityEvents.log(SecurityEventType.PASSWORD_CHANGE_FAILED, account.id(), null, ctx, null);
      if (failed >= maxFailures) {
        users.updatePasswordFailures(
            account.id(), failed, now.plus(Duration.ofMinutes(lockMinutes)));
        securityEvents.log(SecurityEventType.PASSWORD_LOCK_STARTED, account.id(), null, ctx, null);
        lockAlert.notifyLocked(account.id(), account.email(), maxFailures, lockMinutes, ctx);
        throw locked(maxFailures, lockMinutes);
      }
      users.updatePasswordFailures(account.id(), failed, null);
      throw new BusinessException(MsgCode.MSG_51_03).param("n", maxFailures - failed);
    }
    // V-07, BR-03: so bằng giá trị băm
    if (passwordEncoder.matches(password, account.passwordHash())) {
      throw new BusinessException(MsgCode.MSG_51_05, HttpStatus.CONFLICT);
    }

    // Luồng chính bước 6; BR-05: bộ đếm sai mật khẩu về 0
    users.resetPassword(account.id(), passwordEncoder.encode(password));
    // BR-05: hủy phiên trên thiết bị khác, cấp lại phiên cho thiết bị hiện tại
    appSessions.revokeAll(account.id(), sessionId, SessionRevokeReason.PASSWORD_CHANGED);
    IssuedSession session = appSessions.reissue(account.id(), sessionId);
    securityEvents.log(SecurityEventType.PASSWORD_CHANGED, account.id(), null, ctx, null);
    // BR-06: email thông báo như BR-07 của APP-50, gửi sau khi giao dịch commit
    if (account.email() != null) {
      publisher.publishEvent(new PasswordChanged(account.email(), now, ctx.device()));
    }
    return session;
  }

  private static BusinessException locked(int maxFailures, long minutes) {
    return new BusinessException(MsgCode.MSG_51_04, HttpStatus.LOCKED)
        .param("số lần tối đa", maxFailures)
        .param("số phút", minutes);
  }

  /** Số phút còn lại tới [until], làm tròn lên, tối thiểu 1. */
  private static long minutesUntil(Instant until, Instant now) {
    long seconds = Duration.between(now, until).getSeconds();
    return Math.max(1, (seconds + 59) / 60);
  }
}
