package vn.gotogether.auth.service.password;

import java.time.Clock;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.PasswordPolicy;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.domain.VerificationSession;
import vn.gotogether.auth.repository.VerificationSessionRepository;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.otp.EmailOtpSender;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpDeliveryException;
import vn.gotogether.auth.service.otp.OtpSendLimitException;
import vn.gotogether.auth.service.password.PasswordChangedNotifier.PasswordChanged;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.SecureTokens;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Quên mật khẩu (APP-48) và đặt mật khẩu mới (APP-50). Mã OTP mục đích "đặt lại mật khẩu" được kiểm
 * tra ở APP-04 luồng 2 ({@code OtpVerificationService}), cấp phiên đặt lại dùng ở đây.
 */
@Service
@RequiredArgsConstructor
public class PasswordResetService {

  /** Tên chỗ trống trong nội dung MSG-50-01 (msg-catalog). */
  private static final String MSG_50_01_FIELD = "mật khẩu mới / xác nhận mật khẩu mới";

  private final UserAccountApi users;
  private final EmailOtpSender otpSender;
  private final VerificationSessionRepository sessions;
  private final AppSessionService appSessions;
  private final PasswordEncoder passwordEncoder;
  private final SecurityEventLogger securityEvents;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /** Kết quả gửi mã: email nhận mã (để APP-04 hiển thị) và hạn mã. */
  public record ForgotResult(String email, SentOtp otp) {}

  /** APP-48 AC-02, luồng chính bước 4. */
  @Transactional
  public ForgotResult sendCode(String rawEmail, LoginContext ctx) {
    // BR-01: bỏ khoảng trắng đầu, cuối, không phân biệt hoa thường
    String email = EmailNormalizer.clean(rawEmail);
    // V-01, E1 (kiểm tra lại ở máy chủ)
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_48_01);
    }
    // V-02, E2
    if (!EmailFormat.isValid(email)) {
      throw new BusinessException(MsgCode.MSG_48_02);
    }
    // BR-01: tìm tài khoản bằng email chuẩn hóa (QĐ-44)
    String emailNormalized = EmailNormalizer.normalize(email);
    LoginAccount account = activeAccount(emailNormalized);

    try {
      // BR-03: tính vào giới hạn gửi mã chung (BR-03 của APP-04); BR-05: chưa đổi gì ở tài khoản
      SentOtp sent =
          otpSender.send(email, emailNormalized, OtpPurpose.RESET_PASSWORD, null, ctx.device());
      securityEvents.log(
          SecurityEventType.PASSWORD_RESET_REQUESTED, account.id(), email, ctx, null);
      return new ForgotResult(email, sent);
    } catch (OtpSendLimitException e) {
      // V-05, E4
      throw new BusinessException(MsgCode.MSG_48_04, HttpStatus.TOO_MANY_REQUESTS)
          .param("số phút", e.getWaitMinutes());
    } catch (OtpDeliveryException e) {
      // E6: giao dịch rollback nên lần lỗi này không tính vào giới hạn
      throw new BusinessException(MsgCode.MSG_48_07, HttpStatus.SERVICE_UNAVAILABLE);
    }
  }

  /**
   * APP-50 AC-03, luồng chính bước 5, 6. Mọi lỗi kiểm tra ném {@link BusinessException} trước khi
   * ghi gì, nên mật khẩu cũ giữ nguyên.
   *
   * @return {@code true} khi tài khoản chưa có mật khẩu vừa đặt mật khẩu lần đầu qua "Quên mật
   *     khẩu?"
   */
  @Transactional
  public boolean reset(String resetToken, String password, LoginContext ctx) {
    // V-01, E1 (kiểm tra lại ở máy chủ)
    if (password == null || password.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_50_01).param(MSG_50_01_FIELD, "mật khẩu mới");
    }
    Instant now = Instant.now(clock);
    // V-04, E5, BR-04: phiên đặt lại dùng 1 lần, còn hạn. Khóa dòng để 2 lần bấm cùng lúc chỉ 1
    // lần được xử lý (BR-08)
    VerificationSession session =
        sessions
            .lockByTokenHash(SecureTokens.hash(resetToken))
            .filter(s -> s.getPurpose() == OtpPurpose.RESET_PASSWORD)
            .filter(s -> s.getConsumedAt() == null && now.isBefore(s.getExpiresAt()))
            .orElseThrow(PasswordResetService::sessionExpired);
    // V-02, E2: BR-01 (QĐ-70)
    if (!PasswordPolicy.isValid(password)) {
      throw new BusinessException(MsgCode.MSG_50_02);
    }
    // Tài khoản của phiên: đã bị xóa → phiên không dùng được nữa; bị Admin khóa → MSG-01-05
    LoginAccount account =
        users
            .findByEmailNormalized(session.getEmailNormalized())
            .filter(a -> session.getUserId() != null && a.id() == session.getUserId())
            .filter(a -> a.status() != AccountStatus.DELETED)
            .orElseThrow(PasswordResetService::sessionExpired);
    if (account.status() == AccountStatus.LOCKED) {
      throw new BusinessException(MsgCode.MSG_01_05, HttpStatus.FORBIDDEN);
    }

    boolean hadPassword = account.passwordHash() != null;
    // V-05, E4, BR-03: so bằng giá trị băm; tài khoản chưa có mật khẩu thì bỏ qua
    if (hadPassword && passwordEncoder.matches(password, account.passwordHash())) {
      throw new BusinessException(MsgCode.MSG_50_04, HttpStatus.CONFLICT);
    }

    // Luồng chính bước 5, 6; BR-05: bộ đếm sai mật khẩu về 0, gỡ khóa tạm (BR-06 của APP-48)
    users.resetPassword(account.id(), passwordEncoder.encode(password));
    session.setConsumedAt(now);
    if (hadPassword) {
      // BR-06: đăng xuất mọi thiết bị
      appSessions.revokeAll(account.id(), null, SessionRevokeReason.PASSWORD_RESET);
    }
    // BR-06: đặt mật khẩu lần đầu không đăng xuất thiết bị nào (chưa từng có mật khẩu để lộ)
    securityEvents.log(
        hadPassword ? SecurityEventType.PASSWORD_RESET : SecurityEventType.PASSWORD_CREATED,
        account.id(),
        session.getEmail(),
        ctx,
        null);
    // BR-07: email thông báo, gửi sau khi giao dịch commit
    publisher.publishEvent(new PasswordChanged(session.getEmail(), now, ctx.device()));
    return !hadPassword;
  }

  /**
   * A1 của APP-50: người dùng chọn "Hủy" thì hủy phiên đặt lại, mật khẩu cũ giữ nguyên. Phiên không
   * có, hết hạn hoặc đã dùng thì bỏ qua.
   */
  @Transactional
  public void cancel(String resetToken) {
    sessions
        .lockByTokenHash(SecureTokens.hash(resetToken))
        .filter(s -> s.getPurpose() == OtpPurpose.RESET_PASSWORD && s.getConsumedAt() == null)
        .ifPresent(s -> s.setConsumedAt(Instant.now(clock)));
  }

  /** V-03 (MSG-48-03), V-04 (MSG-01-05) của APP-48. */
  private LoginAccount activeAccount(String emailNormalized) {
    Optional<LoginAccount> account =
        users
            .findByEmailNormalized(emailNormalized)
            .filter(a -> a.status() != AccountStatus.DELETED);
    if (account.isEmpty()) {
      // E3, BR-02: báo rõ email chưa đăng ký (QĐ-40)
      throw new BusinessException(MsgCode.MSG_48_03);
    }
    if (account.get().status() == AccountStatus.LOCKED) {
      // E5: khóa do vi phạm; khóa tạm do sai mật khẩu vẫn dùng được (BR-06)
      throw new BusinessException(MsgCode.MSG_01_05, HttpStatus.FORBIDDEN);
    }
    return account.get();
  }

  private static BusinessException sessionExpired() {
    return new BusinessException(MsgCode.MSG_50_05, HttpStatus.GONE);
  }
}
