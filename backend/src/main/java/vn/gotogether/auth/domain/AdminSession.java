package vn.gotogether.auth.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Duration;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/**
 * Phiên đăng nhập Web admin (ADM-01). Hết hạn khi tới {@code expires_at} (8 giờ từ lúc đăng nhập)
 * hoặc không thao tác quá thời gian chờ (30 phút) – BR-05. Token chỉ lưu dạng băm.
 *
 * <p>Không kế thừa {@code BaseEntity}: bảng nhật ký phiên không có cột người tạo / xóa mềm.
 */
@Getter
@Setter
@Entity
@Table(name = "admin_session")
public class AdminSession {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "admin_id", nullable = false)
  private Long adminId;

  @Column(name = "token_hash", nullable = false, length = 100)
  private String tokenHash;

  @Column(name = "ip_address", length = 45)
  private String ipAddress;

  @Column(name = "user_agent", length = 300)
  private String userAgent;

  @Column(name = "created_at", nullable = false, updatable = false)
  private Instant createdAt;

  @Column(name = "last_activity_at", nullable = false)
  private Instant lastActivityAt;

  @Column(name = "expires_at", nullable = false)
  private Instant expiresAt;

  @Column(name = "revoked_at")
  private Instant revokedAt;

  /** ADM-01 BR-05: chưa hủy, chưa quá 8 giờ, và lần thao tác cuối chưa quá {@code idleTimeout}. */
  public boolean isActive(Instant now, Duration idleTimeout) {
    return revokedAt == null
        && expiresAt.isAfter(now)
        && lastActivityAt.plus(idleTimeout).isAfter(now);
  }
}
