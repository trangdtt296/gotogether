package vn.gotogether.auth.service.admin;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.AdminAccount;
import vn.gotogether.auth.domain.AdminAccountStatus;
import vn.gotogether.auth.domain.AdminPasswordToken;
import vn.gotogether.auth.domain.AdminPasswordTokenPurpose;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.PasswordPolicy;
import vn.gotogether.auth.repository.AdminAccountRepository;
import vn.gotogether.auth.repository.AdminPasswordTokenRepository;
import vn.gotogether.auth.repository.AdminSessionRepository;
import vn.gotogether.auth.service.SecureTokens;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.ErrorCode;

/**
 * Mật khẩu quản trị: quên mật khẩu (A1), đặt mật khẩu qua link (A1, A2), đổi mật khẩu của tôi (A3)
 * của ADM-01.
 */
@Service
@RequiredArgsConstructor
public class AdminPasswordService {

  /** A1: link đặt lại mật khẩu hạn 30 phút, dùng 1 lần. */
  static final Duration RESET_TTL = Duration.ofMinutes(30);

  static final String ACTION_RESET_REQUESTED = "ADMIN_PASSWORD_RESET_REQUESTED";
  static final String ACTION_PASSWORD_SET = "ADMIN_PASSWORD_SET";
  static final String ACTION_PASSWORD_CHANGED = "ADMIN_PASSWORD_CHANGED";

  private final AdminAccountRepository accounts;
  private final AdminPasswordTokenRepository tokens;
  private final AdminSessionRepository sessions;
  private final AdminMailer mailer;
  private final AdminAuditLogger audit;
  private final PasswordEncoder passwordEncoder;
  private final AppProperties props;
  private final Clock clock;

  /**
   * A1, AC-02: luôn kết thúc bình thường để web hiện MSG-A01-04, không lộ email có tồn tại hay
   * không. Chỉ gửi link khi email là tài khoản quản trị đang hoạt động.
   */
  @Transactional
  public void requestReset(String rawEmail, AdminClient client) {
    String email = EmailNormalizer.clean(rawEmail);
    if (!EmailFormat.isValid(email)) {
      throw new ApiException(ErrorCode.VALIDATION, "Email chưa đúng định dạng.");
    }
    AdminAccount account = accounts.findByEmailForUpdate(email).orElse(null);
    if (account == null || account.getStatus() != AdminAccountStatus.ACTIVE) {
      return;
    }
    Instant now = Instant.now(clock);
    tokens.invalidateAll(account.getId(), AdminPasswordTokenPurpose.RESET, now);
    String raw = SecureTokens.newToken();
    AdminPasswordToken token = new AdminPasswordToken();
    token.setAdminId(account.getId());
    token.setPurpose(AdminPasswordTokenPurpose.RESET);
    token.setTokenHash(SecureTokens.hash(raw));
    token.setCreatedAt(now);
    token.setExpiresAt(now.plus(RESET_TTL));
    tokens.save(token);
    mailer.resetLink(account.getEmail(), resetLink(raw), RESET_TTL.toMinutes());
    audit.log(
        String.valueOf(account.getId()),
        account.getRole().name(),
        client.ipAddress(),
        ACTION_RESET_REQUESTED,
        AdminLoginService.TARGET,
        String.valueOf(account.getId()),
        "A1");
  }

  /**
   * A1 (link quên mật khẩu) và A2 (link mời của ADM-23): đặt mật khẩu mới. Mở khóa tạm (BR-03),
   * đăng xuất mọi phiên đang mở; link mời thì kích hoạt tài khoản.
   */
  @Transactional
  public void resetWithToken(String rawToken, String newPassword, AdminClient client) {
    Instant now = Instant.now(clock);
    AdminPasswordToken token =
        rawToken == null || rawToken.isBlank()
            ? null
            : tokens.findByTokenHash(SecureTokens.hash(rawToken)).orElse(null);
    if (token == null || !token.isUsable(now)) {
      throw new ApiException(
          ErrorCode.CONFLICT,
          "Link đặt mật khẩu đã hết hạn hoặc đã được dùng. Bạn yêu cầu link mới.");
    }
    requireValidPassword(newPassword);
    AdminAccount account =
        accounts
            .findByIdForUpdate(token.getAdminId())
            .orElseThrow(
                () -> new ApiException(ErrorCode.CONFLICT, "Tài khoản không còn tồn tại."));
    boolean invite = token.getPurpose() == AdminPasswordTokenPurpose.INVITE;
    if (invite
        ? account.getStatus() != AdminAccountStatus.INVITED
        : account.getStatus() != AdminAccountStatus.ACTIVE) {
      throw new ApiException(
          ErrorCode.CONFLICT,
          "Link đặt mật khẩu đã hết hạn hoặc đã được dùng. Bạn yêu cầu link mới.");
    }
    token.setUsedAt(now);
    setPassword(account, newPassword, now);
    if (invite) {
      account.setStatus(AdminAccountStatus.ACTIVE);
    }
    // BR-03: đặt lại mật khẩu thì mở khóa
    account.setFailedPasswordCount(0);
    account.setPasswordLockedUntil(null);
    sessions.revokeAllExcept(account.getId(), -1, now);
    if (!invite) {
      mailer.passwordChanged(account.getEmail());
    }
    audit.log(
        String.valueOf(account.getId()),
        account.getRole().name(),
        client.ipAddress(),
        ACTION_PASSWORD_SET,
        AdminLoginService.TARGET,
        String.valueOf(account.getId()),
        invite ? "A2" : "A1");
  }

  /**
   * A3: đổi mật khẩu khi đã đăng nhập. Thành công thì các phiên khác bị đăng xuất, gửi email thông
   * báo bảo mật, ghi nhật ký (ADM-25).
   */
  @Transactional
  public void change(
      long adminId,
      long currentSessionId,
      String currentPassword,
      String newPassword,
      AdminClient client) {
    AdminAccount account =
        accounts
            .findByIdForUpdate(adminId)
            .orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND));
    if (currentPassword == null
        || account.getPasswordHash() == null
        || !passwordEncoder.matches(currentPassword, account.getPasswordHash())) {
      throw new ApiException(ErrorCode.VALIDATION, "Mật khẩu hiện tại chưa đúng.");
    }
    requireValidPassword(newPassword);
    // A3: mật khẩu mới khác mật khẩu cũ
    if (passwordEncoder.matches(newPassword, account.getPasswordHash())) {
      throw new ApiException(ErrorCode.VALIDATION, "Mật khẩu mới phải khác mật khẩu hiện tại.");
    }
    Instant now = Instant.now(clock);
    setPassword(account, newPassword, now);
    sessions.revokeAllExcept(adminId, currentSessionId, now);
    mailer.passwordChanged(account.getEmail());
    audit.log(
        String.valueOf(adminId),
        account.getRole().name(),
        client.ipAddress(),
        ACTION_PASSWORD_CHANGED,
        AdminLoginService.TARGET,
        String.valueOf(adminId),
        "A3");
  }

  private void setPassword(AdminAccount account, String password, Instant now) {
    account.setPasswordHash(passwordEncoder.encode(password));
    account.setPasswordChangedAt(now);
  }

  /** BR-02 (QĐ-70): cùng quy tắc với mật khẩu app. */
  private static void requireValidPassword(String password) {
    if (!PasswordPolicy.isValid(password)) {
      throw new ApiException(
          ErrorCode.VALIDATION,
          "Mật khẩu 8–20 ký tự, có chữ hoa, chữ thường, chữ số và ký tự đặc biệt, không chứa dấu"
              + " cách.");
    }
  }

  private String resetLink(String rawToken) {
    var auth = props.adminAuth();
    String base = auth == null || auth.webBaseUrl() == null ? "" : auth.webBaseUrl();
    if (base.endsWith("/")) {
      base = base.substring(0, base.length() - 1);
    }
    return base + "/reset-password?token=" + rawToken;
  }
}
