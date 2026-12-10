package vn.gotogether.auth.dto.response;

import java.time.Instant;
import vn.gotogether.auth.service.AdminSessionService.RefreshedSession;

/**
 * Access token admin mới sau khi đổi refresh token (ADM-01 BR-05).
 *
 * @param accessToken access token mới
 * @param expiresAt hết hạn của access token
 * @param sessionExpiresAt hết hạn tuyệt đối của phiên, 8 giờ từ lúc đăng nhập
 */
public record AdminRefreshResponse(
    String accessToken, Instant expiresAt, Instant sessionExpiresAt) {

  public static AdminRefreshResponse of(RefreshedSession s) {
    return new AdminRefreshResponse(s.accessToken(), s.expiresAt(), s.sessionExpiresAt());
  }
}
