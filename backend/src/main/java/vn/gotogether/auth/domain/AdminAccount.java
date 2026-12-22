package vn.gotogether.auth.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.shared.persistence.BaseEntity;
import vn.gotogether.shared.security.AdminRole;

/**
 * Tài khoản Web admin (ADM-01, ADM-23). Tách hoàn toàn với tài khoản người chơi (ADM-01 BR-01). Mật
 * khẩu chỉ lưu dạng băm; khóa xác thực 2 bước lưu dạng mã hóa ({@code totp_secret_enc}).
 */
@Getter
@Setter
@Entity
@Table(name = "admin_account")
public class AdminAccount extends BaseEntity {

  @Column(name = "email", nullable = false, length = 254)
  private String email;

  @Column(name = "full_name", nullable = false, length = 100)
  private String fullName;

  @Column(name = "password_hash", length = 100)
  private String passwordHash;

  @Enumerated(EnumType.STRING)
  @Column(name = "role", nullable = false, length = 20)
  private AdminRole role;

  @Column(name = "sponsor_id")
  private Long sponsorId;

  @Enumerated(EnumType.STRING)
  @Column(name = "status", nullable = false, length = 20)
  private AdminAccountStatus status;

  @Column(name = "totp_secret_enc", length = 500)
  private String totpSecretEnc;

  @Column(name = "totp_enabled", nullable = false)
  private boolean totpEnabled;

  @Column(name = "totp_last_step")
  private Long totpLastStep;

  @Column(name = "failed_password_count", nullable = false)
  private int failedPasswordCount;

  @Column(name = "password_locked_until")
  private Instant passwordLockedUntil;

  @Column(name = "password_changed_at")
  private Instant passwordChangedAt;

  @Column(name = "last_login_at")
  private Instant lastLoginAt;

  /**
   * ADM-01 BR-04 (BR-02 của ADM-23): bắt buộc xác thực 2 bước trừ Nhân viên quán, Nhân viên soát
   * vé.
   */
  public boolean requiresTotp() {
    return role != AdminRole.SHOP_STAFF && role != AdminRole.TICKET_STAFF;
  }

  /** V-02, BR-03: đang trong thời gian khóa tạm. */
  public boolean isTemporarilyLocked(Instant now) {
    return passwordLockedUntil != null && passwordLockedUntil.isAfter(now);
  }
}
