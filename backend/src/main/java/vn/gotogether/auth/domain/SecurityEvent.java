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
 * Một dòng nhật ký bảo mật / đăng nhập (bảng {@code security_event_log}, lưu 90 ngày, NFR-06).
 * Không ghi mật khẩu, OTP hay token; định danh chỉ lưu dạng đã che một phần.
 */
@Getter
@Setter
@Entity
@Table(name = "security_event_log")
public class SecurityEvent {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "user_id")
  private Long userId;

  @Enumerated(EnumType.STRING)
  @Column(name = "event_type", nullable = false, length = 40)
  private SecurityEventType eventType;

  @Column(name = "identifier", length = 100)
  private String identifier;

  @Column(name = "ip_address", length = 45)
  private String ipAddress;

  @Column(name = "device_id", length = 100)
  private String deviceId;

  @Column(name = "user_agent", length = 300)
  private String userAgent;

  @Enumerated(EnumType.STRING)
  @Column(name = "attestation_status", length = 15)
  private AttestationStatus attestationStatus;

  @Column(name = "occurred_at", nullable = false)
  private Instant occurredAt;
}
