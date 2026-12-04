package vn.gotogether.auth.service.admin;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import javax.crypto.SecretKey;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.stereotype.Component;

/**
 * Vé tạm giữa bước mật khẩu và bước mã xác thực 2 bước (ADM-01 luồng chính bước 4): JWT ngắn hạn,
 * chỉ có claim {@code purpose}, không có {@code typ} / {@code sid} nên không dùng làm access token
 * được (bộ kiểm tra phiên của {@code SecurityConfig} từ chối).
 */
@Component
class AdminLoginChallenge {

  static final String CLAIM_PURPOSE = "purpose";
  static final String PURPOSE = "ADMIN_TOTP";

  /** Thời gian tối đa để nhập mã 2 bước sau khi nhập đúng mật khẩu (giới hạn kỹ thuật). */
  static final Duration TTL = Duration.ofMinutes(5);

  private final JwtEncoder encoder;
  private final NimbusJwtDecoder decoder;
  private final Clock clock;

  AdminLoginChallenge(JwtEncoder encoder, SecretKey jwtSecretKey, Clock clock) {
    this.encoder = encoder;
    this.decoder =
        NimbusJwtDecoder.withSecretKey(jwtSecretKey).macAlgorithm(MacAlgorithm.HS256).build();
    this.decoder.setJwtValidator(JwtValidators.createDefault());
    this.clock = clock;
  }

  String issue(long adminId) {
    Instant now = Instant.now(clock);
    JwtClaimsSet claims =
        JwtClaimsSet.builder()
            .issuer("gotogether")
            .subject(String.valueOf(adminId))
            .claim(CLAIM_PURPOSE, PURPOSE)
            .issuedAt(now)
            .expiresAt(now.plus(TTL))
            .build();
    return encoder
        .encode(JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims))
        .getTokenValue();
  }

  /** Id tài khoản của vé còn hạn; vé sai / hết hạn thì rỗng. */
  Optional<Long> verify(String token) {
    if (token == null || token.isBlank()) {
      return Optional.empty();
    }
    try {
      var jwt = decoder.decode(token);
      if (!PURPOSE.equals(jwt.getClaimAsString(CLAIM_PURPOSE))) {
        return Optional.empty();
      }
      return Optional.of(Long.parseLong(jwt.getSubject()));
    } catch (JwtException | NumberFormatException e) {
      return Optional.empty();
    }
  }
}
