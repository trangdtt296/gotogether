package vn.gotogether.auth.service;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.security.AccountType;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.shared.security.CurrentPrincipal;

/**
 * Cấp access token ngắn hạn ({@code app.jwt.access-ttl}). Refresh token không phải JWT mà là chuỗi
 * ngẫu nhiên lưu dạng băm trong bảng phiên (module auth).
 */
@Service
@RequiredArgsConstructor
public class JwtService {

  private final JwtEncoder jwtEncoder;
  private final AppProperties props;
  private final Clock clock;

  /** Access token của người chơi, gắn với phiên {@code user_session.id}. */
  public AccessToken issueAppToken(long userId, long sessionId) {
    return issue(claims(String.valueOf(userId), AccountType.APP, sessionId));
  }

  /** Access token của admin, gắn với phiên {@code admin_session.id} (ADM-01). */
  public AccessToken issueAdminToken(long adminId, long sessionId, AdminRole role, Long sponsorId) {
    JwtClaimsSet.Builder claims =
        claims(String.valueOf(adminId), AccountType.ADMIN, sessionId)
            .claim(CurrentPrincipal.CLAIM_ROLE, role.name());
    if (sponsorId != null) {
      claims.claim(CurrentPrincipal.CLAIM_SPONSOR, sponsorId);
    }
    return issue(claims);
  }

  private JwtClaimsSet.Builder claims(String subject, AccountType type, long sessionId) {
    return JwtClaimsSet.builder()
        .issuer("gotogether")
        .subject(subject)
        .claim(CurrentPrincipal.CLAIM_TYPE, type.name())
        .claim(CurrentPrincipal.CLAIM_SESSION, sessionId);
  }

  private AccessToken issue(JwtClaimsSet.Builder builder) {
    Instant now = Instant.now(clock);
    Instant expiresAt = now.plus(props.jwt().accessTtl());
    JwtClaimsSet claims = builder.issuedAt(now).expiresAt(expiresAt).build();
    JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
    String value = jwtEncoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
    return new AccessToken(value, expiresAt);
  }

  /** Access token và thời điểm hết hạn. */
  public record AccessToken(String value, Instant expiresAt) {}
}
