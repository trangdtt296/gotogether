package vn.gotogether.shared.security;

import java.util.Optional;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;

/**
 * Đọc thông tin người đang gọi API từ access token.
 *
 * <p>Claim: {@code sub} = id tài khoản, {@code typ} = {@link AccountType}, {@code sid} = id phiên,
 * {@code role} = {@link AdminRole} (chỉ admin), {@code sponsorId} = nhà tài trợ được gắn (Nhân viên
 * quán, QĐ-63).
 */
public final class CurrentPrincipal {

  public static final String CLAIM_TYPE = "typ";
  public static final String CLAIM_SESSION = "sid";
  public static final String CLAIM_ROLE = "role";
  public static final String CLAIM_SPONSOR = "sponsorId";

  private CurrentPrincipal() {}

  public static Optional<Jwt> jwt() {
    Authentication auth = SecurityContextHolder.getContext().getAuthentication();
    if (auth instanceof JwtAuthenticationToken token) {
      return Optional.of(token.getToken());
    }
    return Optional.empty();
  }

  /** Id tài khoản đang đăng nhập; lỗi nếu chưa đăng nhập. */
  public static long accountId() {
    return Long.parseLong(requireJwt().getSubject());
  }

  public static long sessionId() {
    return ((Number) requireJwt().getClaim(CLAIM_SESSION)).longValue();
  }

  public static Optional<AccountType> accountType() {
    return jwt().map(j -> j.getClaimAsString(CLAIM_TYPE)).map(AccountType::valueOf);
  }

  public static Optional<AdminRole> adminRole() {
    return jwt()
        .filter(j -> AccountType.ADMIN.name().equals(j.getClaimAsString(CLAIM_TYPE)))
        .map(j -> j.getClaimAsString(CLAIM_ROLE))
        .map(AdminRole::valueOf);
  }

  /** Nhà tài trợ được gắn với tài khoản Nhân viên quán (QĐ-63). */
  public static Optional<Long> sponsorId() {
    return jwt().map(j -> j.getClaim(CLAIM_SPONSOR)).map(v -> ((Number) v).longValue());
  }

  private static Jwt requireJwt() {
    return jwt().orElseThrow(() -> new IllegalStateException("Chưa đăng nhập"));
  }
}
