package vn.gotogether.auth.service.login;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.login.LoginFinisher.LoginTrace;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Đăng nhập bằng Tên đăng nhập / Email và Mật khẩu (luồng chính, E2, E3, E5, E9 của APP-03).
 *
 * <p>Giao dịch không rollback khi ném {@link BusinessException}: bộ đếm sai mật khẩu và nhật ký bảo
 * mật vẫn được lưu khi trả lỗi cho app.
 */
@Service
@RequiredArgsConstructor
public class PasswordLoginService {

  private final UserAccountApi users;
  private final LoginThrottle throttle;
  private final LoginFinisher finisher;
  private final LockAlertNotifier lockAlert;
  private final PasswordEncoder passwordEncoder;
  private final SystemParameterApi params;
  private final Clock clock;

  /** Hash giả để so mật khẩu khi định danh không tồn tại, thời gian trả lời như tài khoản thật. */
  private volatile String dummyHash;

  /**
   * @param rawIdentifier nội dung ô "Tên đăng nhập hoặc Email"
   * @param restore người dùng chọn khôi phục tài khoản đang chờ xóa (AC-13)
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public LoginOutcome login(
      String rawIdentifier, String password, boolean restore, LoginContext ctx) {
    // V-01, V-02 (kiểm tra lại ở máy chủ)
    if (rawIdentifier == null || rawIdentifier.isBlank()) {
      throw new BusinessException(MsgCode.MSG_03_01);
    }
    if (password == null || password.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_03_02);
    }
    String identifier = normalizeIdentifier(rawIdentifier);
    AttestationStatus attestation = throttle.checkAttestation(ctx, identifier);
    throttle.checkNotThrottled(ctx, identifier, attestation);
    LoginTrace trace = finisher.trace(identifier, ctx, attestation);

    Optional<LoginAccount> found = users.findForPasswordLogin(identifier);
    if (found.isEmpty()) {
      // BR-04: định danh không tồn tại luôn nhận MSG-03-03, không có số lần thử còn lại
      passwordEncoder.matches(password, dummyHash());
      trace.log(SecurityEventType.LOGIN_FAILED, null);
      throw new BusinessException(MsgCode.MSG_03_03, HttpStatus.UNAUTHORIZED);
    }
    LoginAccount account = found.get();
    int maxFailures = params.getInt(ParamKey.AUTH_PASSWORD_MAX_FAILURES);
    int lockMinutes = params.getInt(ParamKey.AUTH_PASSWORD_LOCK_MINUTES);
    Instant now = Instant.now(clock);

    int failed = account.failedPasswordCount();
    Instant lockedUntil = account.passwordLockedUntil();
    if (lockedUntil != null) {
      if (lockedUntil.isAfter(now)) {
        // V-04, E3 bước 2: đang khóa tạm thì nhập đúng mật khẩu vẫn báo MSG-03-04
        trace.log(SecurityEventType.LOGIN_PASSWORD_LOCKED, account.id());
        throw locked(maxFailures, LoginThrottle.minutesUntil(lockedUntil, now));
      }
      // BR-05: hết thời gian khóa thì tự mở khóa, bộ đếm về 0
      failed = 0;
      users.updatePasswordFailures(account.id(), 0, null);
    }

    boolean matches =
        account.passwordHash() != null && passwordEncoder.matches(password, account.passwordHash());
    if (!matches) {
      if (account.passwordHash() == null) {
        passwordEncoder.matches(password, dummyHash());
      }
      failed++;
      trace.log(SecurityEventType.LOGIN_FAILED, account.id());
      if (failed >= maxFailures) {
        // BR-05, E3: sai lần thứ {max} thì khóa đăng nhập bằng mật khẩu {lockMinutes} phút
        users.updatePasswordFailures(
            account.id(), failed, now.plus(Duration.ofMinutes(lockMinutes)));
        trace.log(SecurityEventType.PASSWORD_LOCK_STARTED, account.id());
        lockAlert.notifyLocked(account.id(), account.email(), maxFailures, lockMinutes, ctx);
        throw locked(maxFailures, lockMinutes);
      }
      users.updatePasswordFailures(account.id(), failed, null);
      // E2 bước 2: ngưỡng báo số lần thử còn lại đọc từ ADM-22
      if (failed >= params.getInt(ParamKey.AUTH_PASSWORD_WARN_FROM)) {
        // E2 bước 2: MSG-03-05 kèm số lần thử còn lại
        throw new BusinessException(MsgCode.MSG_03_05, HttpStatus.UNAUTHORIZED)
            .param("n", maxFailures - failed)
            .param("số phút khóa", lockMinutes);
      }
      throw new BusinessException(MsgCode.MSG_03_03, HttpStatus.UNAUTHORIZED);
    }

    return finisher.finish(account, LoginMethod.PASSWORD, restore, true, false, trace);
  }

  /**
   * BR-02, BR-03: bỏ khoảng trắng đầu, cuối và đổi chữ thường; có @ thì chuẩn hóa email (QĐ-44).
   */
  static String normalizeIdentifier(String raw) {
    String value = raw == null ? "" : raw.strip().toLowerCase(Locale.ROOT);
    return value.indexOf('@') >= 0 ? EmailNormalizer.normalize(value) : value;
  }

  private String dummyHash() {
    String hash = dummyHash;
    if (hash == null) {
      hash = passwordEncoder.encode("gotogether-dummy-password");
      dummyHash = hash;
    }
    return hash;
  }

  private static BusinessException locked(int maxFailures, long minutes) {
    return new BusinessException(MsgCode.MSG_03_04, HttpStatus.LOCKED)
        .param("số lần tối đa", maxFailures)
        .param("số phút", minutes);
  }
}
