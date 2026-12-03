package vn.gotogether.auth.service.login;

import java.util.List;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtClaimNames;
import org.springframework.security.oauth2.jwt.JwtClaimValidator;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtTimestampValidator;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import vn.gotogether.auth.service.login.SocialTokenVerifier.SocialProfile;

/**
 * Xác minh ID token Sign in with Apple (APP-03 A9, V-09, QĐ-46): chữ ký theo khóa công khai của
 * Apple (JWKS), issuer là Apple, audience là Bundle ID của app GoTogether, còn hạn dùng.
 *
 * <p>BR-14: chấp nhận mọi email Apple trả về, kể cả email ẩn …@privaterelay.appleid.com. Apple
 * không gửi tên trong ID token nên tên để trống.
 */
final class AppleIdTokenVerifier {

  static final String ISSUER = "https://appleid.apple.com";

  private final JwtDecoder decoder;

  AppleIdTokenVerifier(String jwkSetUri, List<String> clientIds) {
    this(withValidator(NimbusJwtDecoder.withJwkSetUri(jwkSetUri).build(), clientIds));
  }

  AppleIdTokenVerifier(JwtDecoder decoder) {
    this.decoder = decoder;
  }

  /** Gắn bộ kiểm tra: còn hạn, issuer Apple, audience là Bundle ID của GoTogether. */
  static NimbusJwtDecoder withValidator(NimbusJwtDecoder nimbus, List<String> clientIds) {
    nimbus.setJwtValidator(
        new DelegatingOAuth2TokenValidator<>(
            new JwtTimestampValidator(),
            new JwtClaimValidator<String>(JwtClaimNames.ISS, ISSUER::equals),
            new JwtClaimValidator<List<String>>(
                JwtClaimNames.AUD,
                aud -> aud != null && aud.stream().anyMatch(clientIds::contains))));
    return nimbus;
  }

  /**
   * @return thông tin Apple ID; {@code null} khi token không hợp lệ
   */
  SocialProfile verify(String idToken) {
    Jwt jwt;
    try {
      jwt = decoder.decode(idToken);
    } catch (JwtException e) {
      return null;
    }
    String subject = jwt.getSubject();
    if (subject == null || subject.isBlank()) {
      return null;
    }
    // Apple trả email_verified dạng chuỗi "true" hoặc boolean tùy phiên bản
    Object verified = jwt.getClaim("email_verified");
    boolean emailVerified = Boolean.TRUE.equals(verified) || "true".equals(verified);
    return new SocialProfile(subject, jwt.getClaimAsString("email"), emailVerified, null, null);
  }
}
