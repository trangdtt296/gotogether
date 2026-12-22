package vn.gotogether.auth.service.admin;

import java.time.Instant;
import vn.gotogether.shared.security.AdminRole;

/**
 * Kết quả một bước đăng nhập Web admin (ADM-01).
 *
 * @param step bước tiếp theo
 * @param challengeToken vé để gửi mã 2 bước (khi {@code step} là TOTP_REQUIRED /
 *     TOTP_SETUP_REQUIRED)
 * @param totpSecret khóa 2 bước mới để cài vào ứng dụng xác thực (chỉ khi TOTP_SETUP_REQUIRED)
 * @param totpUri địa chỉ {@code otpauth://} để hiện mã QR (chỉ khi TOTP_SETUP_REQUIRED)
 * @param accessToken access token ngắn hạn (chỉ khi AUTHENTICATED)
 * @param expiresAt hết hạn của access token (chỉ khi AUTHENTICATED)
 * @param refreshToken refresh token để đổi access token mới (chỉ khi AUTHENTICATED)
 * @param sessionExpiresAt hết hạn tuyệt đối của phiên, 8 giờ (chỉ khi AUTHENTICATED)
 * @param role vai trò, để chuyển tới màn hình mặc định (BR-06, chỉ khi AUTHENTICATED)
 */
public record AdminLoginResult(
    Step step,
    String challengeToken,
    String totpSecret,
    String totpUri,
    String accessToken,
    Instant expiresAt,
    String refreshToken,
    Instant sessionExpiresAt,
    AdminRole role) {

  /** Bước tiếp theo của luồng đăng nhập. */
  public enum Step {
    /** Đăng nhập xong, đã có phiên. */
    AUTHENTICATED,
    /** BR-04: nhập mã 6 số từ ứng dụng xác thực. */
    TOTP_REQUIRED,
    /** A2: vai trò bắt buộc 2 bước nhưng chưa cài, quét mã QR rồi nhập mã 6 số. */
    TOTP_SETUP_REQUIRED
  }

  static AdminLoginResult totp(String challenge) {
    return new AdminLoginResult(
        Step.TOTP_REQUIRED, challenge, null, null, null, null, null, null, null);
  }

  static AdminLoginResult totpSetup(String challenge, String secret, String uri) {
    return new AdminLoginResult(
        Step.TOTP_SETUP_REQUIRED, challenge, secret, uri, null, null, null, null, null);
  }

  static AdminLoginResult authenticated(
      String accessToken,
      Instant expiresAt,
      String refreshToken,
      Instant sessionExpiresAt,
      AdminRole role) {
    return new AdminLoginResult(
        Step.AUTHENTICATED,
        null,
        null,
        null,
        accessToken,
        expiresAt,
        refreshToken,
        sessionExpiresAt,
        role);
  }
}
