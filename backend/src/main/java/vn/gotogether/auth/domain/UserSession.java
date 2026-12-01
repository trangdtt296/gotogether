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
import vn.gotogether.auth.api.SessionRevokeReason;

/**
 * Phiên đăng nhập app theo thiết bị. Refresh token chỉ lưu dạng băm ({@code token_hash}). Mỗi lần
 * làm mới thì đổi token và gia hạn {@code expires_at} thêm {@code auth.session.idle_days} ngày, nên
 * phiên hết hạn sau số ngày đó không mở app (APP-03 BR-09, NFR-06).
 *
 * <p>Không kế thừa {@code BaseEntity}: bảng nhật ký phiên không có cột người tạo / xóa mềm.
 */
@Getter
@Setter
@Entity
@Table(name = "user_session")
public class UserSession {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "user_id", nullable = false)
  private Long userId;

  @Column(name = "token_hash", nullable = false, length = 100)
  private String tokenHash;

  @Column(name = "device_id", length = 100)
  private String deviceId;

  @Column(name = "device_name", length = 100)
  private String deviceName;

  @Enumerated(EnumType.STRING)
  @Column(name = "platform", length = 10)
  private DevicePlatform platform;

  @Enumerated(EnumType.STRING)
  @Column(name = "login_method", nullable = false, length = 20)
  private LoginMethod loginMethod;

  @Column(name = "ip_address", length = 45)
  private String ipAddress;

  @Column(name = "created_at", nullable = false, updatable = false)
  private Instant createdAt;

  @Column(name = "last_used_at", nullable = false)
  private Instant lastUsedAt;

  @Column(name = "expires_at", nullable = false)
  private Instant expiresAt;

  @Column(name = "revoked_at")
  private Instant revokedAt;

  @Enumerated(EnumType.STRING)
  @Column(name = "revoke_reason", length = 30)
  private SessionRevokeReason revokeReason;

  /** Phiên còn dùng được: chưa hủy và chưa quá hạn. */
  public boolean isActive(Instant now) {
    return revokedAt == null && expiresAt.isAfter(now);
  }

  public void revoke(Instant now, SessionRevokeReason reason) {
    if (revokedAt == null) {
      revokedAt = now;
      revokeReason = reason;
    }
  }
}
