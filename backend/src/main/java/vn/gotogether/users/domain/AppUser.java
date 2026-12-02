package vn.gotogether.users.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.shared.persistence.BaseEntity;
import vn.gotogether.users.api.AccountStatus;

/**
 * Tài khoản người chơi (bảng {@code app_user}). Hiện ánh xạ phần đăng nhập và các cột hồ sơ cần cho
 * APP-03; phần hồ sơ còn lại thêm khi làm APP-05, APP-41.
 */
@Getter
@Setter
@Entity
@Table(name = "app_user")
public class AppUser extends BaseEntity {

  @Column(name = "username", length = 20)
  private String username;

  @Column(name = "email", length = 254)
  private String email;

  @Column(name = "email_normalized", length = 254)
  private String emailNormalized;

  @Column(name = "password_hash", length = 100)
  private String passwordHash;

  @Enumerated(EnumType.STRING)
  @Column(name = "status", nullable = false, length = 20)
  private AccountStatus status = AccountStatus.ACTIVE;

  @Column(name = "failed_password_count", nullable = false)
  private int failedPasswordCount;

  @Column(name = "password_locked_until")
  private Instant passwordLockedUntil;

  @Column(name = "last_active_at")
  private Instant lastActiveAt;

  /** Gợi ý sẵn cho APP-05 khi tạo bằng Google / Apple (A1 bước 4 của APP-03). */
  @Column(name = "display_name", length = 30)
  private String displayName;

  @Column(name = "avatar_url", length = 500)
  private String avatarUrl;

  @Column(name = "profile_completed_at")
  private Instant profileCompletedAt;

  @Column(name = "deletion_requested_at")
  private Instant deletionRequestedAt;
}
