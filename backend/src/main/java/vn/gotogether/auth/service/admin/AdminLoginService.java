package vn.gotogether.auth.service.admin;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.OptionalLong;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.AdminAccount;
import vn.gotogether.auth.domain.AdminAccountStatus;
import vn.gotogether.auth.domain.AdminSession;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.repository.AdminAccountRepository;
import vn.gotogether.auth.repository.AdminSessionRepository;
import vn.gotogether.auth.service.AdminSessionService;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.SecureTokens;

/**
 * Đăng nhập Web admin bằng Email + Mật khẩu và mã xác thực 2 bước (ADM-01 luồng chính, A2, E1 tới
 * E3).
 *
 * <p>Giao dịch không rollback khi ném {@link BusinessException}: bộ đếm sai, thời điểm khóa và nhật
 * ký vẫn được lưu khi trả lỗi.
 */
@Service
@RequiredArgsConstructor
public class AdminLoginService {

  static final String ACTION_LOGIN_SUCCESS = "ADMIN_LOGIN_SUCCESS";
  static final String ACTION_LOGIN_FAILED = "ADMIN_LOGIN_FAILED";
  static final String ACTION_LOGIN_LOCKED = "ADMIN_LOGIN_LOCK_STARTED";
  static final String ACTION_TOTP_ENABLED = "ADMIN_TOTP_ENABLED";
  static final String TARGET = "ADMIN_ACCOUNT";

  private final AdminAccountRepository accounts;
  private final AdminSessionRepository sessions;
  private final AdminSessionService sessionService;
  private final JwtService jwtService;
  private final AdminLoginChallenge challenge;
  private final TotpSecretCipher cipher;
  private final AdminMailer mailer;
  private final AdminAuditLogger audit;
  private final PasswordEncoder passwordEncoder;
  private final SystemParameterApi params;
  private final AppProperties props;
  private final Clock clock;

  /** Hash giả để so mật khẩu khi email không tồn tại, thời gian trả lời như tài khoản thật. */
  private volatile String dummyHash;

  /** AC-01: bấm "Đăng nhập". */
  @Transactional(noRollbackFor = BusinessException.class)
  public AdminLoginResult login(String rawEmail, String password, AdminClient client) {
    String email = EmailNormalizer.clean(rawEmail);
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_A01_08); // ô Email trống
    }
    if (password == null || password.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_A01_09); // ô Mật khẩu trống
    }
    Instant now = Instant.now(clock);
    AdminAccount account = accounts.findByEmailForUpdate(email).orElse(null);
    if (account == null || account.getPasswordHash() == null) {
      // V-01, E1, BR-01: email không có tài khoản quản trị (kể cả email người chơi app, AT-02) hoặc
      // chưa đặt mật khẩu từ email mời: cùng MSG-A01-01, không nói rõ sai ô nào
      passwordEncoder.matches(password, dummyHash());
      audit.log(mask(email), null, client.ipAddress(), ACTION_LOGIN_FAILED, TARGET, null, "E1");
      track(null, "FAILED");
      throw wrongCredentials();
    }

    // V-02, BR-03: đang khóa tạm thì nhập đúng mật khẩu vẫn bị chặn (AT-01)
    checkNotTemporarilyLocked(account, now, client);

    if (!passwordEncoder.matches(password, account.getPasswordHash())) {
      registerFailure(account, now, client, "E1");
      throw wrongCredentials();
    }
    // Đúng mật khẩu: bộ đếm về 0; bước mã 2 bước đếm lại từ đầu (V-04)
    account.setFailedPasswordCount(0);
    account.setPasswordLockedUntil(null);

    // V-03, E3: tài khoản bị Quản trị khóa ở ADM-23. Kiểm tra sau mật khẩu để không lộ email nào có
    // tài khoản
    checkAccountUsable(account, client);

    if (!twoFactorEnabled() || !account.requiresTotp()) {
      // Quyết định ngày 04/12/2026: MVP chưa bật xác thực 2 bước (BR-04, V-04, A2 phát triển sau).
      // BR-04: Nhân viên quán, Nhân viên soát vé không bắt buộc 2 bước
      return finish(account, now, client);
    }
    String ticket = challenge.issue(account.getId());
    if (account.isTotpEnabled() && account.getTotpSecretEnc() != null) {
      return AdminLoginResult.totp(ticket);
    }
    // A2: lần đầu đăng nhập vai trò bắt buộc 2 bước: tạo khóa mới, chỉ bật sau khi nhập đúng mã
    String secret = Totp.newSecret();
    account.setTotpSecretEnc(cipher.encrypt(secret));
    account.setTotpEnabled(false);
    account.setTotpLastStep(null);
    return AdminLoginResult.totpSetup(
        ticket, secret, Totp.otpauthUri(issuer(), account.getEmail(), secret));
  }

  /** Bước 4 của luồng chính / A2: nhập mã xác thực 6 số. */
  @Transactional(noRollbackFor = BusinessException.class)
  public AdminLoginResult verifyTotp(String challengeToken, String code, AdminClient client) {
    if (!twoFactorEnabled()) {
      throw new ApiException(ErrorCode.NOT_FOUND, "Xác thực 2 bước chưa được bật.");
    }
    long adminId =
        challenge
            .verify(challengeToken)
            .orElseThrow(
                () ->
                    new ApiException(
                        ErrorCode.BAD_REQUEST,
                        "Bước xác thực đã hết hạn. Bạn đăng nhập lại từ đầu."));
    AdminAccount account =
        accounts
            .findByIdForUpdate(adminId)
            .orElseThrow(() -> new ApiException(ErrorCode.BAD_REQUEST, "Bạn đăng nhập lại."));
    Instant now = Instant.now(clock);
    checkNotTemporarilyLocked(account, now, client);
    checkAccountUsable(account, client);
    if (account.getTotpSecretEnc() == null) {
      throw new ApiException(ErrorCode.BAD_REQUEST, "Bạn đăng nhập lại.");
    }

    OptionalLong step =
        Totp.verify(
            cipher.decrypt(account.getTotpSecretEnc()), code, now, account.getTotpLastStep());
    if (step.isEmpty()) {
      // V-04: sai mã 5 lần thì khóa tạm như V-02
      registerFailure(account, now, client, "V-04");
      throw new BusinessException(MsgCode.MSG_A01_07, HttpStatus.UNAUTHORIZED);
    }
    account.setTotpLastStep(step.getAsLong());
    account.setFailedPasswordCount(0);
    account.setPasswordLockedUntil(null);
    if (!account.isTotpEnabled()) {
      account.setTotpEnabled(true);
      audit.log(
          id(account),
          account.getRole().name(),
          client.ipAddress(),
          ACTION_TOTP_ENABLED,
          TARGET,
          id(account),
          "A2");
    }
    return finish(account, now, client);
  }

  /** Bước 5: tạo phiên, ghi nhật ký đăng nhập, trả vai trò để chuyển màn mặc định (BR-06). */
  private AdminLoginResult finish(AdminAccount account, Instant now, AdminClient client) {
    AdminSession session = new AdminSession();
    session.setAdminId(account.getId());
    // Cột token_hash giữ băm của refresh token; access token là JWT mang id phiên
    String refreshToken = SecureTokens.newToken();
    session.setTokenHash(SecureTokens.hash(refreshToken));
    session.setIpAddress(client.ipAddress());
    session.setUserAgent(truncate(client.userAgent(), 300));
    session.setCreatedAt(now);
    session.setLastActivityAt(now);
    session.setExpiresAt(sessionService.expiresAt(now));
    sessions.save(session);

    account.setLastLoginAt(now);
    var token =
        jwtService.issueAdminToken(
            account.getId(),
            session.getId(),
            account.getRole(),
            account.getSponsorId(),
            sessionService.accessExpiresAt(now, session.getExpiresAt()));
    audit.log(
        id(account),
        account.getRole().name(),
        client.ipAddress(),
        ACTION_LOGIN_SUCCESS,
        TARGET,
        id(account),
        null);
    track(account, "SUCCESS");
    return AdminLoginResult.authenticated(
        token.value(), token.expiresAt(), refreshToken, session.getExpiresAt(), account.getRole());
  }

  private void checkNotTemporarilyLocked(AdminAccount account, Instant now, AdminClient client) {
    if (account.isTemporarilyLocked(now)) {
      audit.log(
          id(account),
          account.getRole().name(),
          client.ipAddress(),
          ACTION_LOGIN_FAILED,
          TARGET,
          id(account),
          "V-02");
      track(account, "LOCKED");
      throw temporarilyLocked(minutesUntil(account.getPasswordLockedUntil(), now));
    }
    if (account.getPasswordLockedUntil() != null) {
      // BR-03: hết 15 phút thì tự mở khóa, bộ đếm về 0
      account.setPasswordLockedUntil(null);
      account.setFailedPasswordCount(0);
    }
  }

  private void checkAccountUsable(AdminAccount account, AdminClient client) {
    if (account.getStatus() == AdminAccountStatus.ACTIVE) {
      return;
    }
    audit.log(
        id(account),
        account.getRole().name(),
        client.ipAddress(),
        ACTION_LOGIN_FAILED,
        TARGET,
        id(account),
        "V-03");
    track(account, "ACCOUNT_LOCKED");
    throw new BusinessException(MsgCode.MSG_A01_03, HttpStatus.FORBIDDEN);
  }

  /** Sai mật khẩu / mã 2 bước: tăng bộ đếm, đủ ngưỡng thì khóa tạm và gửi email cảnh báo (E2). */
  private void registerFailure(AdminAccount account, Instant now, AdminClient client, String rule) {
    // BR-03: cùng tham số với app ở ADM-22
    int maxFailures = params.getInt(ParamKey.AUTH_PASSWORD_MAX_FAILURES);
    int lockMinutes = params.getInt(ParamKey.AUTH_PASSWORD_LOCK_MINUTES);
    int failed = account.getFailedPasswordCount() + 1;
    account.setFailedPasswordCount(failed);
    audit.log(
        id(account),
        account.getRole().name(),
        client.ipAddress(),
        ACTION_LOGIN_FAILED,
        TARGET,
        id(account),
        rule);
    track(account, "FAILED");
    if (failed >= maxFailures) {
      account.setPasswordLockedUntil(now.plus(Duration.ofMinutes(lockMinutes)));
      audit.log(
          id(account),
          account.getRole().name(),
          client.ipAddress(),
          ACTION_LOGIN_LOCKED,
          TARGET,
          id(account),
          "BR-03");
      mailer.lockAlert(account.getEmail(), maxFailures, lockMinutes);
      throw temporarilyLocked(lockMinutes);
    }
  }

  /** Sự kiện đo lường {@code admin_login} (ADM-01 mục 13): vai trò, kết quả. */
  private static void track(AdminAccount account, String result) {
    ServerEvents.record(
        "admin_login",
        "role",
        account == null ? "UNKNOWN" : account.getRole().name(),
        "result",
        result);
  }

  private static BusinessException wrongCredentials() {
    return new BusinessException(MsgCode.MSG_A01_01, HttpStatus.UNAUTHORIZED);
  }

  private static BusinessException temporarilyLocked(long minutes) {
    return new BusinessException(MsgCode.MSG_A01_02, HttpStatus.LOCKED).param("số phút", minutes);
  }

  /** Số phút còn lại, làm tròn lên, tối thiểu 1. */
  static long minutesUntil(Instant until, Instant now) {
    long seconds = Math.max(0, Duration.between(now, until).toSeconds());
    return Math.max(1, (seconds + 59) / 60);
  }

  /** Che email trong nhật ký khi chưa xác định được tài khoản: {@code li***an@gotogether.vn}. */
  static String mask(String email) {
    int at = email.indexOf('@');
    String local = at >= 0 ? email.substring(0, at) : email;
    String domain = at >= 0 ? email.substring(at) : "";
    String masked =
        local.length() <= 4
            ? (local.isEmpty() ? "" : local.charAt(0)) + "***"
            : local.substring(0, 2) + "***" + local.substring(local.length() - 2);
    return masked + domain;
  }

  /**
   * Xác thực 2 bước (BR-04) bật / tắt bằng {@code app.admin-auth.two-factor-enabled}. MVP tắt
   * (quyết định ngày 04/12/2026, docs/ba-notes.md); code giữ sẵn để bật lại.
   */
  private boolean twoFactorEnabled() {
    var auth = props.adminAuth();
    return auth != null && auth.twoFactorEnabled();
  }

  private String issuer() {
    var auth = props.adminAuth();
    return auth == null || auth.totpIssuer() == null ? "GoTogether Admin" : auth.totpIssuer();
  }

  private String dummyHash() {
    String hash = dummyHash;
    if (hash == null) {
      hash = passwordEncoder.encode("gotogether-dummy-password");
      dummyHash = hash;
    }
    return hash;
  }

  private static String id(AdminAccount account) {
    return String.valueOf(account.getId());
  }

  private static String truncate(String value, int max) {
    return value == null || value.length() <= max ? value : value.substring(0, max);
  }
}
