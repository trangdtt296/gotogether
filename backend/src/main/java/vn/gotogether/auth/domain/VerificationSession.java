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
 * Phiên cấp sau khi mã OTP đúng (bảng {@code verification_session}, APP-04 luồng chính bước 5, 6):
 * phiên đăng ký dùng ở APP-52 (BR-12, QĐ-42) hoặc phiên đặt lại mật khẩu dùng ở APP-50 (BR-07). Chỉ
 * dùng 1 lần; token chỉ lưu dạng băm.
 *
 * <p>Không kế thừa {@code BaseEntity}: bảng phiên không có cột người tạo / xóa mềm.
 */
@Getter
@Setter
@Entity
@Table(name = "verification_session")
public class VerificationSession {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "token_hash", nullable = false, length = 100)
  private String tokenHash;

  @Enumerated(EnumType.STRING)
  @Column(name = "purpose", nullable = false, length = 20)
  private OtpPurpose purpose;

  /** Email người dùng đã nhập (đã bỏ khoảng trắng, chữ thường). */
  @Column(name = "email", nullable = false, length = 254)
  private String email;

  @Column(name = "email_normalized", nullable = false, length = 254)
  private String emailNormalized;

  @Column(name = "otp_id")
  private Long otpId;

  /** Tài khoản cần đặt lại mật khẩu (luồng 2); luồng 1 chưa có tài khoản (QĐ-42). */
  @Column(name = "user_id")
  private Long userId;

  @Column(name = "terms_version_id")
  private Long termsVersionId;

  @Column(name = "sensitive_version_id")
  private Long sensitiveVersionId;

  @Column(name = "consented_at")
  private Instant consentedAt;

  @Column(name = "created_at", nullable = false)
  private Instant createdAt;

  @Column(name = "expires_at", nullable = false)
  private Instant expiresAt;

  @Column(name = "consumed_at")
  private Instant consumedAt;
}
