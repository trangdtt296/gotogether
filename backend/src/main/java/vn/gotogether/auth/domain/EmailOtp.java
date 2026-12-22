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
 * Một lần gửi mã OTP email (bảng {@code email_otp}, lưu 90 ngày, NFR-06). Mỗi dòng là một lần gửi
 * thành công, dùng để đếm giới hạn gửi mã (BR-03 của APP-04). Chỉ lưu mã đã băm.
 */
@Getter
@Setter
@Entity
@Table(name = "email_otp")
public class EmailOtp {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "email_normalized", nullable = false, length = 254)
  private String emailNormalized;

  @Enumerated(EnumType.STRING)
  @Column(name = "purpose", nullable = false, length = 20)
  private OtpPurpose purpose;

  @Column(name = "code_hash", nullable = false, length = 100)
  private String codeHash;

  @Column(name = "sent_at", nullable = false)
  private Instant sentAt;

  @Column(name = "expires_at", nullable = false)
  private Instant expiresAt;

  @Column(name = "failed_attempts", nullable = false)
  private int failedAttempts;

  @Column(name = "invalidated_at")
  private Instant invalidatedAt;

  @Column(name = "verified_at")
  private Instant verifiedAt;

  @Column(name = "ip_address", length = 45)
  private String ipAddress;

  @Column(name = "device_id", length = 100)
  private String deviceId;

  /** Phiên bản "Điều khoản sử dụng và Chính sách quyền riêng tư" đã tích (BR-09 của APP-49). */
  @Column(name = "terms_version_id")
  private Long termsVersionId;

  /** Phiên bản "Chính sách dữ liệu nhạy cảm" đã tích (BR-09 của APP-49). */
  @Column(name = "sensitive_version_id")
  private Long sensitiveVersionId;

  @Column(name = "consented_at")
  private Instant consentedAt;
}
