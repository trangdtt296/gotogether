package vn.gotogether.auth.service.account;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.domain.VerificationSession;
import vn.gotogether.auth.repository.VerificationSessionRepository;
import vn.gotogether.auth.service.SecureTokens;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.otp.EmailOtpSender;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpSendLimitException;
import vn.gotogether.auth.service.otp.OtpVerificationService;
import vn.gotogether.groups.api.GroupAccountApi;
import vn.gotogether.groups.api.GroupAccountApi.AccountGroup;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.DeletionSource;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Xóa tài khoản từ trang công khai (ADM-24): chỉ xác thực bằng OTP email (BR-02), rồi chờ xóa 30
 * ngày như trong app (BR-03).
 */
@Service
@RequiredArgsConstructor
public class WebAccountDeletionService {

  private final UserAccountApi users;
  private final GroupAccountApi groups;
  private final EmailOtpSender otpSender;
  private final OtpVerificationService otpVerification;
  private final VerificationSessionRepository sessions;
  private final PendingDeletionStarter pendingDeletion;
  private final SecurityEventLogger securityEvents;
  private final SystemParameterApi params;
  private final Clock clock;

  /**
   * Kết quả sau khi mã đúng.
   *
   * @param token phiên để bấm "Xác nhận xóa"; {@code null} khi tài khoản đang chờ xóa (E2)
   * @param purgeAfter ngày xóa vĩnh viễn, chỉ có khi đang chờ xóa
   */
  public record Verified(
      String token, String username, List<AccountGroup> groups, Instant purgeAfter) {}

  /** AC-01, BR-01. Email không có tài khoản vẫn trả kết quả như thường (E1). */
  @Transactional
  public SentOtp sendCode(String rawEmail, LoginContext ctx) {
    String email = EmailNormalizer.clean(rawEmail);
    // V-01
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_48_01);
    }
    if (!EmailFormat.isValid(email)) {
      throw new BusinessException(MsgCode.MSG_48_02);
    }
    String emailNormalized = EmailNormalizer.normalize(email);
    Optional<LoginAccount> account = users.findByEmailNormalized(emailNormalized);
    try {
      SentOtp sent =
          otpSender.sendWithoutDisclosure(
              account.map(LoginAccount::email).orElse(null),
              emailNormalized,
              OtpPurpose.DELETE_ACCOUNT,
              ctx.device());
      // Mục 11: nhật ký yêu cầu, lưu 90 ngày (BR-04)
      securityEvents.log(
          SecurityEventType.ACCOUNT_DELETION_OTP_SENT,
          account.map(LoginAccount::id).orElse(null),
          email,
          ctx,
          null);
      return sent;
    } catch (OtpSendLimitException e) {
      // E3
      throw new BusinessException(MsgCode.MSG_04_05, HttpStatus.TOO_MANY_REQUESTS)
          .param("số phút", e.getWaitMinutes());
    }
  }

  /** Luồng chính bước 3, 4 (V-02, E2, E3). Lần nhập sai vẫn được lưu nên không rollback. */
  @Transactional(noRollbackFor = BusinessException.class)
  public Verified verify(String rawEmail, String code) {
    otpVerification.consume(rawEmail, OtpPurpose.DELETE_ACCOUNT, code);
    String email = EmailNormalizer.clean(rawEmail);
    String emailNormalized = EmailNormalizer.normalize(email);
    LoginAccount account =
        users
            .findByEmailNormalized(emailNormalized)
            .orElseThrow(WebAccountDeletionService::sessionExpired);
    rejectLocked(account);
    if (account.status() == AccountStatus.PENDING_DELETION) {
      return new Verified(null, account.username(), List.of(), account.deletionPurgeAfter());
    }

    Instant now = Instant.now(clock);
    String token = SecureTokens.newToken();
    VerificationSession session = new VerificationSession();
    session.setTokenHash(SecureTokens.hash(token));
    session.setPurpose(OtpPurpose.DELETE_ACCOUNT);
    session.setEmail(email);
    session.setEmailNormalized(emailNormalized);
    session.setUserId(account.id());
    session.setCreatedAt(now);
    session.setExpiresAt(
        now.plus(Duration.ofMinutes(params.getInt(ParamKey.AUTH_RESET_SESSION_MINUTES))));
    sessions.save(session);
    return new Verified(token, account.username(), groups.groupsOf(account.id()), null);
  }

  /** AC-02. Gửi lại sau khi đã xóa thành công (mất mạng lúc nhận kết quả) trả về cùng ngày xóa. */
  @Transactional
  public Instant confirm(String token, LoginContext ctx) {
    Instant now = Instant.now(clock);
    VerificationSession session =
        sessions
            .lockByTokenHash(SecureTokens.hash(token))
            .filter(s -> s.getPurpose() == OtpPurpose.DELETE_ACCOUNT && s.getUserId() != null)
            .filter(s -> now.isBefore(s.getExpiresAt()))
            .orElseThrow(WebAccountDeletionService::sessionExpired);
    LoginAccount account =
        users.lockById(session.getUserId()).orElseThrow(WebAccountDeletionService::sessionExpired);
    if (account.status() == AccountStatus.PENDING_DELETION) {
      return account.deletionPurgeAfter();
    }
    rejectLocked(account);
    if (session.getConsumedAt() != null) {
      throw sessionExpired();
    }
    session.setConsumedAt(now);
    Instant purgeAfter = pendingDeletion.start(account, DeletionSource.WEB, ctx);
    // Mục 13
    ServerEvents.record("web_delete_request");
    return purgeAfter;
  }

  /**
   * Tài khoản bị admin khóa không xóa được ở đây: chuyển sang chờ xóa rồi khôi phục trong app sẽ
   * thoát được khóa (ADM-16 BR-01). Chỉ báo sau khi mã đúng nên không lộ trạng thái.
   */
  private static void rejectLocked(LoginAccount account) {
    if (account.status() == AccountStatus.LOCKED) {
      throw new BusinessException(MsgCode.MSG_01_05, HttpStatus.FORBIDDEN);
    }
  }

  private static BusinessException sessionExpired() {
    return new BusinessException(MsgCode.MSG_A24_03, HttpStatus.GONE);
  }
}
