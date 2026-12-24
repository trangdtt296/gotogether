package vn.gotogether.auth.service.admin;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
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
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.SecureTokens;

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
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_A01_08);
    }
    if (!EmailFormat.isValid(email)) {
      throw new BusinessException(MsgCode.MSG_A01_10); // BR-02, QĐ-43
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
   * Kiểm tra link khi mở trang (không tiêu thụ link): còn dùng được không, và là link mời hay link
   * quên mật khẩu (để trang nói đúng việc cần làm tiếp). Không nhận ra mã thì coi như link thường.
   */
  @Transactional(readOnly = true)
  public LinkCheck checkToken(String rawToken) {
    Instant now = Instant.now(clock);
    AdminPasswordToken token =
        rawToken == null || rawToken.isBlank()
            ? null
            : tokens.findOneByTokenHash(SecureTokens.hash(rawToken)).orElse(null);
    if (token == null) {
      return new LinkCheck(false, false);
    }
    boolean invite = token.getPurpose() == AdminPasswordTokenPurpose.INVITE;
    AdminAccount account = accounts.findById(token.getAdminId()).orElse(null);
    boolean valid =
        token.isUsable(now)
            && account != null
            && account.getStatus()
                == (invite ? AdminAccountStatus.INVITED : AdminAccountStatus.ACTIVE);
    return new LinkCheck(valid, invite);
  }

  /** Kết quả kiểm tra link: còn dùng được không; có phải link mời (ADM-23) không. */
  public record LinkCheck(boolean valid, boolean invite) {}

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
      throw linkExpired();
    }
    requireValidPassword(newPassword);
    AdminAccount account =
        accounts
            .findByIdForUpdate(token.getAdminId())
            .orElseThrow(AdminPasswordService::linkExpired);
    boolean invite = token.getPurpose() == AdminPasswordTokenPurpose.INVITE;
    if (invite
        ? account.getStatus() != AdminAccountStatus.INVITED
        : account.getStatus() != AdminAccountStatus.ACTIVE) {
      throw linkExpired();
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
      throw new BusinessException(MsgCode.MSG_A01_12); // A3
    }
    requireValidPassword(newPassword);
    // A3: mật khẩu mới khác mật khẩu cũ
    if (passwordEncoder.matches(newPassword, account.getPasswordHash())) {
      throw new BusinessException(MsgCode.MSG_A01_13);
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
      throw new BusinessException(MsgCode.MSG_A01_14);
    }
  }

  /** Link hết hạn, đã dùng, hoặc tài khoản không còn ở trạng thái đặt mật khẩu được. */
  private static BusinessException linkExpired() {
    return new BusinessException(MsgCode.MSG_A01_11, HttpStatus.CONFLICT);
  }

  /** Link trong email (đặt lại mật khẩu, lời mời ADM-23): trang đặt mật khẩu của Web admin. */
  String resetLink(String rawToken) {
    var auth = props.adminAuth();
    String base = auth == null || auth.webBaseUrl() == null ? "" : auth.webBaseUrl();
    if (base.endsWith("/")) {
      base = base.substring(0, base.length() - 1);
    }
    return base + "/reset-password?token=" + rawToken;
  }
}
