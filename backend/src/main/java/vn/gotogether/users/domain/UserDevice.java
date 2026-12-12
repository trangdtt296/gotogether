package vn.gotogether.users.domain;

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
 * Máy của người dùng nhận thông báo đẩy (APP-06, APP-42). Bảng chỉ có {@code created_at} và {@code
 * last_seen_at} nên không kế thừa {@code BaseEntity}. {@code push_token} là Firebase Installation
 * ID (FID).
 */
@Getter
@Setter
@Entity
@Table(name = "user_device")
public class UserDevice {

  public enum Platform {
    IOS,
    ANDROID
  }

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "user_id", nullable = false)
  private Long userId;

  @Column(name = "device_id", nullable = false, length = 100)
  private String deviceId;

  @Enumerated(EnumType.STRING)
  @Column(name = "platform", nullable = false, length = 10)
  private Platform platform;

  @Column(name = "push_token", length = 500)
  private String pushToken;

  @Column(name = "app_version", length = 20)
  private String appVersion;

  @Column(name = "last_seen_at", nullable = false)
  private Instant lastSeenAt;

  @Column(name = "created_at", nullable = false, updatable = false)
  private Instant createdAt;
}
