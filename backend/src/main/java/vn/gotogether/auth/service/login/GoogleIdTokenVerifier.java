package vn.gotogether.auth.service.login;

import java.util.List;
import java.util.Set;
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
 * Xác minh ID token Google (APP-03 A1, V-09): chữ ký theo khóa công khai của Google (JWKS), issuer
 * là Google, audience là một trong các Client ID của GoTogether, còn hạn dùng.
 */
final class GoogleIdTokenVerifier {

  private static final Set<String> ISSUERS =
      Set.of("accounts.google.com", "https://accounts.google.com");

  private final JwtDecoder decoder;

  GoogleIdTokenVerifier(String jwkSetUri, List<String> clientIds) {
    this(withValidator(NimbusJwtDecoder.withJwkSetUri(jwkSetUri).build(), clientIds));
  }

  GoogleIdTokenVerifier(JwtDecoder decoder) {
    this.decoder = decoder;
  }

  /** Gắn bộ kiểm tra: còn hạn, issuer Google, audience là Client ID của GoTogether. */
  static NimbusJwtDecoder withValidator(NimbusJwtDecoder nimbus, List<String> clientIds) {
    nimbus.setJwtValidator(
        new DelegatingOAuth2TokenValidator<>(
            new JwtTimestampValidator(),
            new JwtClaimValidator<String>(JwtClaimNames.ISS, ISSUERS::contains),
            new JwtClaimValidator<List<String>>(
                JwtClaimNames.AUD,
                aud -> aud != null && aud.stream().anyMatch(clientIds::contains))));
    return nimbus;
  }

  /**
   * @return thông tin tài khoản Google; {@code null} khi token không hợp lệ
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
    Boolean emailVerified = jwt.getClaimAsBoolean("email_verified");
    return new SocialProfile(
        subject,
        jwt.getClaimAsString("email"),
        Boolean.TRUE.equals(emailVerified),
        jwt.getClaimAsString("name"),
        jwt.getClaimAsString("picture"));
  }
}
