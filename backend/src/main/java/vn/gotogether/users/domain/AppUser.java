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
 * Tài khoản người chơi (bảng {@code app_user}): phần đăng nhập (APP-03) và hồ sơ (APP-05, APP-41).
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

  /** Ngày sinh dạng ISO đã mã hóa cấp trường (BR-03 của APP-05, NFR-06), xem BirthDateCipher. */
  @Column(name = "birth_date_enc", length = 200)
  private String birthDateEnc;

  /** Năm sinh, chỉ dùng thống kê (BR-03 của APP-05). */
  @Column(name = "birth_year")
  private Short birthYear;

  @Enumerated(EnumType.STRING)
  @Column(name = "gender", length = 20)
  private Gender gender;

  @Column(name = "main_city_id")
  private Long mainCityId;

  /**
   * Ảnh đại diện: địa chỉ ảnh Google (điền sẵn, BR-06 của APP-05) hoặc khóa file đã tải lên kho ảnh
   * (BR-05).
   */
  @Column(name = "avatar_url", length = 500)
  private String avatarUrl;

  @Column(name = "profile_completed_at")
  private Instant profileCompletedAt;

  @Column(name = "deletion_requested_at")
  private Instant deletionRequestedAt;
}
