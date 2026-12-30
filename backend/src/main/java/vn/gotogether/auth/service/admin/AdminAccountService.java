package vn.gotogether.auth.service.admin;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.AdminAccount;
import vn.gotogether.auth.domain.AdminAccountStatus;
import vn.gotogether.auth.domain.AdminPasswordToken;
import vn.gotogether.auth.domain.AdminPasswordTokenPurpose;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.dto.response.AdminAccountResponse;
import vn.gotogether.auth.repository.AdminAccountRepository;
import vn.gotogether.auth.repository.AdminPasswordTokenRepository;
import vn.gotogether.auth.repository.AdminSessionRepository;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.shared.security.SecureTokens;

/**
 * ADM-23 Tài khoản quản trị: danh sách, thêm + gửi lời mời, khóa / mở khóa (A1), đổi vai trò (A2),
 * xóa (A3), gửi lại lời mời. Không ai khóa, đổi vai trò, xóa được chính mình (BR-05). Mọi thay đổi
 * ghi nhật ký quản trị (BR-03).
 */
@Service
@RequiredArgsConstructor
public class AdminAccountService {

  /** AC-01 bước 3: link mời hạn 24 giờ. */
  static final Duration INVITE_TTL = Duration.ofHours(24);

  /**
   * Quyết định 10/12/2026: MVP chỉ 3 vai trò; Tài trợ, Nhân viên quán, Nhân viên soát vé để sau.
   */
  private static final Set<AdminRole> MVP_ROLES =
      Set.of(AdminRole.ADMIN, AdminRole.CONTENT, AdminRole.MODERATOR);

  static final String ACTION_CREATE = "ADMIN_ACCOUNT_CREATE";
  static final String ACTION_LOCK = "ADMIN_ACCOUNT_LOCK";
  static final String ACTION_UNLOCK = "ADMIN_ACCOUNT_UNLOCK";
  static final String ACTION_ROLE_CHANGE = "ADMIN_ACCOUNT_ROLE_CHANGE";
  static final String ACTION_INVITE_RESEND = "ADMIN_ACCOUNT_INVITE_RESEND";
  static final String ACTION_DELETE = "ADMIN_ACCOUNT_DELETE";

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  private final AdminAccountRepository accounts;
  private final AdminPasswordTokenRepository tokens;
  private final AdminSessionRepository sessions;
  private final AdminPasswordService passwordService;
  private final AdminMailer mailer;
  private final AdminAuditLogger audit;
  private final Clock clock;

  @Transactional(readOnly = true)
  public List<AdminAccountResponse> list() {
    return accounts.findAllActive().stream().map(AdminAccountResponse::of).toList();
  }

  /** AC-01: tạo tài khoản ở trạng thái "Đã mời" và gửi email đặt mật khẩu. */
  @Transactional
  public AdminAccountResponse invite(
      String rawEmail, String fullName, AdminRole role, Actor actor) {
    String email = EmailNormalizer.clean(rawEmail);
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_A01_08);
    }
    if (!EmailFormat.isValid(email)) {
      throw new BusinessException(MsgCode.MSG_A01_10); // QĐ-43
    }
    requireMvpRole(role);
    // V-01: email chưa có tài khoản quản trị
    if (accounts.findByEmailForUpdate(email).isPresent()) {
      throw new BusinessException(MsgCode.MSG_A23_01, HttpStatus.CONFLICT);
    }
    AdminAccount account = new AdminAccount();
    account.setEmail(email);
    account.setFullName(fullName.trim());
    account.setRole(role);
    account.setStatus(AdminAccountStatus.INVITED);
    accounts.save(account);
    sendInvite(account, Instant.now(clock));
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_CREATE,
        AdminLoginService.TARGET,
        String.valueOf(account.getId()),
        null,
        role.name(),
        "AC-01");
    return AdminAccountResponse.of(account);
  }

  /** A1: khóa thì đăng xuất ngay, không đăng nhập được (MSG-A01-03). */
  @Transactional
  public AdminAccountResponse lock(long id, Actor actor) {
    AdminAccount account = require(id);
    if (account.getStatus() == AdminAccountStatus.LOCKED) {
      return AdminAccountResponse.of(account);
    }
    requireNotSelf(id, actor);
    requireAnotherActiveAdministrator(account); // V-03
    String before = account.getStatus().name();
    account.setStatus(AdminAccountStatus.LOCKED);
    sessions.revokeAllExcept(id, -1, Instant.now(clock));
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_LOCK,
        AdminLoginService.TARGET,
        String.valueOf(id),
        before,
        account.getStatus().name(),
        "A1");
    return AdminAccountResponse.of(account);
  }

  /** A1: mở khóa. Chưa từng đặt mật khẩu thì về "Đã mời", ngược lại về "Hoạt động". */
  @Transactional
  public AdminAccountResponse unlock(long id, Actor actor) {
    AdminAccount account = require(id);
    if (account.getStatus() != AdminAccountStatus.LOCKED) {
      return AdminAccountResponse.of(account);
    }
    account.setStatus(
        account.getPasswordHash() == null ? AdminAccountStatus.INVITED : AdminAccountStatus.ACTIVE);
    account.setFailedPasswordCount(0);
    account.setPasswordLockedUntil(null);
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_UNLOCK,
        AdminLoginService.TARGET,
        String.valueOf(id),
        AdminAccountStatus.LOCKED.name(),
        account.getStatus().name(),
        "A1");
    return AdminAccountResponse.of(account);
  }

  /**
   * A2: đổi vai trò. Token đang dùng mang vai trò cũ nên hủy mọi phiên của tài khoản: lần gọi kế
   * tiếp phải đăng nhập lại và nhận quyền mới.
   */
  @Transactional
  public AdminAccountResponse changeRole(long id, AdminRole role, Actor actor) {
    requireMvpRole(role);
    AdminAccount account = require(id);
    if (account.getRole() == role) {
      return AdminAccountResponse.of(account);
    }
    requireNotSelf(id, actor);
    if (role != AdminRole.ADMIN) {
      requireAnotherActiveAdministrator(account); // V-03: hạ vai trò Quản trị cuối cùng
    }
    AdminRole before = account.getRole();
    account.setRole(role);
    sessions.revokeAllExcept(id, -1, Instant.now(clock));
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_ROLE_CHANGE,
        AdminLoginService.TARGET,
        String.valueOf(id),
        before.name(),
        role.name(),
        "A2");
    return AdminAccountResponse.of(account);
  }

  /** Gửi lại lời mời cho tài khoản chưa đặt mật khẩu (link cũ hết hiệu lực). */
  @Transactional
  public void resendInvite(long id, Actor actor) {
    AdminAccount account = require(id);
    if (account.getStatus() != AdminAccountStatus.INVITED) {
      throw new ApiException(ErrorCode.CONFLICT, "Tài khoản này đã đặt mật khẩu.");
    }
    sendInvite(account, Instant.now(clock));
    audit.log(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_INVITE_RESEND,
        AdminLoginService.TARGET,
        String.valueOf(id),
        "AC-01");
  }

  /**
   * A3: xóa tài khoản. Lời mời chưa kích hoạt thì xóa hẳn; tài khoản đã dùng chỉ đánh dấu xóa và
   * đăng xuất ngay, để nhật ký (ADM-25) và lịch sử xử lý vẫn hiện đúng người.
   */
  @Transactional
  public void delete(long id, Actor actor) {
    AdminAccount account = require(id);
    requireNotSelf(id, actor);
    requireAnotherActiveAdministrator(account); // V-03
    tokens.deleteByAdminId(id);
    if (account.getStatus() == AdminAccountStatus.INVITED && account.getLastLoginAt() == null) {
      sessions.deleteByAdminId(id);
      accounts.delete(account);
    } else {
      sessions.revokeAllExcept(id, -1, Instant.now(clock));
      account.setDeleted(true);
    }
    accounts.flush();
    audit.log(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        ACTION_DELETE,
        AdminLoginService.TARGET,
        String.valueOf(id),
        account.getEmail());
  }

  // ---------------------------------------------------------------- nội bộ

  private void sendInvite(AdminAccount account, Instant now) {
    tokens.invalidateAll(account.getId(), AdminPasswordTokenPurpose.INVITE, now);
    String raw = SecureTokens.newToken();
    AdminPasswordToken token = new AdminPasswordToken();
    token.setAdminId(account.getId());
    token.setPurpose(AdminPasswordTokenPurpose.INVITE);
    token.setTokenHash(SecureTokens.hash(raw));
    token.setCreatedAt(now);
    token.setExpiresAt(now.plus(INVITE_TTL));
    tokens.save(token);
    mailer.invite(
        account.getEmail(),
        account.getFullName(),
        account.getRole().label(),
        passwordService.resetLink(raw),
        INVITE_TTL.toHours());
  }

  private AdminAccount require(long id) {
    return accounts.findByIdForUpdate(id).orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND));
  }

  /** BR-05, V-04: tránh Quản trị tự làm mất quyền vào Web admin của chính mình. */
  private static void requireNotSelf(long id, Actor actor) {
    if (String.valueOf(id).equals(actor.accountId())) {
      throw new BusinessException(MsgCode.MSG_A23_04, HttpStatus.CONFLICT);
    }
  }

  private static void requireMvpRole(AdminRole role) {
    if (!MVP_ROLES.contains(role)) {
      throw new ApiException(ErrorCode.BAD_REQUEST, "Vai trò này chưa được hỗ trợ.");
    }
  }

  /**
   * V-03, BR-03: khóa hoặc hạ vai trò một Quản trị đang hoạt động thì phải còn Quản trị đang hoạt
   * động khác (AT-02).
   */
  private void requireAnotherActiveAdministrator(AdminAccount target) {
    if (target.getRole() != AdminRole.ADMIN || target.getStatus() != AdminAccountStatus.ACTIVE) {
      return;
    }
    long others =
        accounts.findAllByRoleForUpdate(AdminRole.ADMIN).stream()
            .filter(a -> a.getStatus() == AdminAccountStatus.ACTIVE)
            .filter(a -> !a.getId().equals(target.getId()))
            .count();
    if (others == 0) {
      throw new BusinessException(MsgCode.MSG_A23_03, HttpStatus.CONFLICT);
    }
  }
}
