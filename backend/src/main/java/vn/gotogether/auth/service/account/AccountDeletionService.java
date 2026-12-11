package vn.gotogether.auth.service.account;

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
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.account.AccountDeletionNotifier.DeletionRequested;
import vn.gotogether.auth.service.login.LockAlertNotifier;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.otp.EmailOtpSender;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpDeliveryException;
import vn.gotogether.auth.service.otp.OtpSendLimitException;
import vn.gotogether.auth.service.otp.OtpVerificationService;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/** Xóa tài khoản ở APP-42 (A3): xác thực lại (BR-10) rồi chuyển sang chờ xóa 30 ngày (BR-11). */
@Service
@RequiredArgsConstructor
public class AccountDeletionService {

  /** BR-11: thời gian chờ xóa, cố định 30 ngày trong SRS (MSG-42-04, MSG-42-05). */
  static final Duration PENDING_PERIOD = Duration.ofDays(30);

  private final UserAccountApi users;
  private final AppSessionService appSessions;
  private final EmailOtpSender otpSender;
  private final OtpVerificationService otpVerification;
  private final PasswordEncoder passwordEncoder;
  private final SystemParameterApi params;
  private final SecurityEventLogger securityEvents;
  private final LockAlertNotifier lockAlert;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /**
   * BR-10: tài khoản chưa có mật khẩu bấm "Gửi mã" để nhận OTP qua email (theo quy tắc mã của
   * APP-04). Dịch vụ email lỗi thì giao dịch rollback nên lần gửi này không tính vào giới hạn.
   */
  @Transactional
  public SentOtp sendOtp(long userId, DeviceInfo device) {
    LoginAccount account = active(userId);
    if (account.passwordHash() != null) {
      throw new ApiException(ErrorCode.CONFLICT, "Tài khoản có mật khẩu xác thực bằng mật khẩu.");
    }
    try {
      SentOtp sent =
          otpSender.send(
              account.email(),
              EmailNormalizer.normalize(account.email()),
              OtpPurpose.DELETE_ACCOUNT,
              null,
              device);
      securityEvents.log(
          SecurityEventType.ACCOUNT_DELETION_OTP_SENT,
          userId,
          null,
          new LoginContext(device, null, null),
          null);
      return sent;
    } catch (OtpSendLimitException e) {
      // BR-03 của APP-04
      throw new BusinessException(MsgCode.MSG_04_05, HttpStatus.TOO_MANY_REQUESTS)
          .param("số phút", e.getWaitMinutes());
    } catch (OtpDeliveryException e) {
      throw new BusinessException(MsgCode.MSG_04_09, HttpStatus.SERVICE_UNAVAILABLE);
    }
  }

  /**
   * AC-12: kiểm tra mật khẩu hoặc mã (BR-10), đúng thì chờ xóa, đăng xuất mọi thiết bị và gửi email
   * xác nhận (A3 bước 3). Lần nhập sai vẫn được lưu nên không rollback khi ném {@link
   * BusinessException}.
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public void delete(long userId, String password, String code, LoginContext ctx) {
    LoginAccount account = active(userId);
    if (account.passwordHash() != null) {
      checkPassword(account, password, ctx);
    } else {
      checkCode(account, code, ctx);
    }

    Instant now = Instant.now(clock);
    Instant purgeAfter = now.plus(PENDING_PERIOD);
    users.requestDeletion(userId, now, purgeAfter);
    // A3 bước 3: đăng xuất trên mọi thiết bị
    appSessions.revokeAll(userId, null, SessionRevokeReason.ACCOUNT_DELETED);
    securityEvents.log(SecurityEventType.ACCOUNT_DELETION_REQUESTED, userId, null, ctx, null);
    if (account.email() != null) {
      publisher.publishEvent(new DeletionRequested(account.email(), purgeAfter));
    }
  }

  /** BR-10: sai mật khẩu tính vào bộ đếm BR-05 của APP-03 (MSG-42-12). */
  private void checkPassword(LoginAccount account, String password, LoginContext ctx) {
    int maxFailures = params.getInt(ParamKey.AUTH_PASSWORD_MAX_FAILURES);
    int lockMinutes = params.getInt(ParamKey.AUTH_PASSWORD_LOCK_MINUTES);
    Instant now = Instant.now(clock);
    int failed = account.failedPasswordCount();
    Instant lockedUntil = account.passwordLockedUntil();
    if (lockedUntil != null) {
      if (lockedUntil.isAfter(now)) {
        throw locked(maxFailures, minutesUntil(lockedUntil, now));
      }
      // BR-05 của APP-03: hết thời gian khóa thì tự mở khóa, bộ đếm về 0
      failed = 0;
      users.updatePasswordFailures(account.id(), 0, null);
    }
    if (password == null || password.isEmpty()) {
      // App chỉ bật "Xác nhận xóa" khi đã nhập (AC-12); ô trống không tính là lần sai
      throw new BusinessException(MsgCode.MSG_42_12).param("n", maxFailures - failed);
    }
    if (!passwordEncoder.matches(password, account.passwordHash())) {
      failed++;
      securityEvents.log(
          SecurityEventType.ACCOUNT_DELETION_REAUTH_FAILED, account.id(), null, ctx, null);
      if (failed >= maxFailures) {
        users.updatePasswordFailures(
            account.id(), failed, now.plus(Duration.ofMinutes(lockMinutes)));
        securityEvents.log(SecurityEventType.PASSWORD_LOCK_STARTED, account.id(), null, ctx, null);
        lockAlert.notifyLocked(account.id(), account.email(), maxFailures, lockMinutes, ctx);
        throw locked(maxFailures, lockMinutes);
      }
      users.updatePasswordFailures(account.id(), failed, null);
      throw new BusinessException(MsgCode.MSG_42_12).param("n", maxFailures - failed);
    }
    if (failed > 0) {
      users.updatePasswordFailures(account.id(), 0, null);
    }
  }

  /** BR-10: mã OTP theo quy tắc BR-01 tới BR-04 của APP-04; mã sai báo MSG-42-12. */
  private void checkCode(LoginAccount account, String code, LoginContext ctx) {
    try {
      otpVerification.consume(account.email(), OtpPurpose.DELETE_ACCOUNT, code);
    } catch (BusinessException e) {
      if (e.getMsgCode() == MsgCode.MSG_04_01) {
        securityEvents.log(
            SecurityEventType.ACCOUNT_DELETION_REAUTH_FAILED, account.id(), null, ctx, null);
        throw new BusinessException(MsgCode.MSG_42_12).param("n", e.getParams().get("n"));
      }
      throw e; // MSG-04-02 (sai quá số lần), MSG-04-03 (hết hạn)
    }
  }

  private LoginAccount active(long userId) {
    return users
        .lockById(userId)
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
  }

  /** Sai quá số lần thì khóa tạm như APP-51 (MSG-51-04). */
  private static BusinessException locked(int maxFailures, long minutes) {
    return new BusinessException(MsgCode.MSG_51_04, HttpStatus.LOCKED)
        .param("số lần tối đa", maxFailures)
        .param("số phút", minutes);
  }

  private static long minutesUntil(Instant until, Instant now) {
    long seconds = Duration.between(now, until).getSeconds();
    return Math.max(1, (seconds + 59) / 60);
  }
}
