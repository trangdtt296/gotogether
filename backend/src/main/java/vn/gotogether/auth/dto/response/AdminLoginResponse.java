package vn.gotogether.auth.dto.response;

import java.time.Instant;
import vn.gotogether.auth.service.admin.AdminLoginResult;
import vn.gotogether.shared.security.AdminRole;

/**
 * Kết quả một bước đăng nhập Web admin (ADM-01). Web admin (BFF) giữ {@code accessToken} trong
 * cookie HttpOnly, không đưa xuống trình duyệt.
 *
 * @param step AUTHENTICATED | TOTP_REQUIRED | TOTP_SETUP_REQUIRED
 * @param challengeToken vé để gửi mã 2 bước
 * @param totpSecret khóa 2 bước để nhập tay vào ứng dụng xác thực (chỉ khi cài lần đầu, A2)
 * @param totpUri địa chỉ otpauth:// để hiện mã QR (chỉ khi cài lần đầu, A2)
 * @param accessToken access token ngắn hạn (chỉ khi AUTHENTICATED)
 * @param expiresAt hết hạn của access token
 * @param refreshToken refresh token, BFF giữ trong cookie HttpOnly (chỉ khi AUTHENTICATED)
 * @param sessionExpiresAt hết hạn tuyệt đối của phiên, 8 giờ (BR-05)
 * @param role vai trò, để chuyển màn hình mặc định (BR-06)
 */
public record AdminLoginResponse(
    AdminLoginResult.Step step,
    String challengeToken,
    String totpSecret,
    String totpUri,
    String accessToken,
    Instant expiresAt,
    String refreshToken,
    Instant sessionExpiresAt,
    AdminRole role) {

  public static AdminLoginResponse of(AdminLoginResult r) {
    return new AdminLoginResponse(
        r.step(),
        r.challengeToken(),
        r.totpSecret(),
        r.totpUri(),
        r.accessToken(),
        r.expiresAt(),
        r.refreshToken(),
        r.sessionExpiresAt(),
        r.role());
  }
}
