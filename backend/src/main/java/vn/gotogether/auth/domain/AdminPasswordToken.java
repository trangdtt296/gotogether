package vn.gotogether.auth.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/**
 * Link đặt mật khẩu Web admin, dùng 1 lần (A1, A2 của ADM-01). Token chỉ lưu dạng băm.
 *
 * <p>Không kế thừa {@code BaseEntity}: bảng không có cột người tạo / xóa mềm.
 */
@Getter
@Setter
@Entity
@Table(name = "admin_password_token")
public class AdminPasswordToken {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "admin_id", nullable = false)
  private Long adminId;

  @Enumerated(EnumType.STRING)
  @Column(name = "purpose", nullable = false, length = 20)
  private AdminPasswordTokenPurpose purpose;

  @Column(name = "token_hash", nullable = false, length = 100)
  private String tokenHash;

  @Column(name = "expires_at", nullable = false)
  private Instant expiresAt;

  @Column(name = "used_at")
  private Instant usedAt;

  @Column(name = "created_at", nullable = false, updatable = false)
  private Instant createdAt;

  /** Chưa dùng và chưa hết hạn. */
  public boolean isUsable(Instant now) {
    return usedAt == null && expiresAt.isAfter(now);
  }
}
