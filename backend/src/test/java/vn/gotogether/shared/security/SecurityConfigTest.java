package vn.gotogether.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.support.StaticListableBeanFactory;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.oauth2.jwt.Jwt;

class SecurityConfigTest {

  private static Jwt jwt(String type, Object sid, String role) {
    Jwt.Builder b =
        Jwt.withTokenValue("t")
            .header("alg", "HS256")
            .subject("7")
            .issuedAt(Instant.now())
            .expiresAt(Instant.now().plusSeconds(60));
    if (type != null) {
      b.claim(CurrentPrincipal.CLAIM_TYPE, type);
    }
    if (sid != null) {
      b.claim(CurrentPrincipal.CLAIM_SESSION, sid);
    }
    if (role != null) {
      b.claim(CurrentPrincipal.CLAIM_ROLE, role);
    }
    return b.build();
  }

  private static ObjectProvider<SessionStatusChecker> checker(SessionStatusChecker c) {
    StaticListableBeanFactory factory = new StaticListableBeanFactory();
    factory.addBean("checker", c);
    return factory.getBeanProvider(SessionStatusChecker.class);
  }

  @Test
  void ADM01_BR01_tokenAppVaAdminCoAuthorityRieng() {
    assertThat(SecurityConfig.authorities(jwt("APP", 1L, null)))
        .extracting(GrantedAuthority::getAuthority)
        .containsExactly("ACCOUNT_APP");
    assertThat(SecurityConfig.authorities(jwt("ADMIN", 1L, "MODERATOR")))
        .extracting(GrantedAuthority::getAuthority)
        .containsExactly("ACCOUNT_ADMIN", "ROLE_MODERATOR");
  }

  @Test
  void APP51_BR05_phienDaHuyThiTokenBiTuChoi() {
    var validator = SecurityConfig.sessionValidator(checker((type, sid) -> sid != 5L));
    assertThat(validator.validate(jwt("APP", 4L, null)).hasErrors()).isFalse();
    assertThat(validator.validate(jwt("APP", 5L, null)).hasErrors()).isTrue();
  }

  @Test
  void tokenThieuLoaiHoacPhienThiTuChoi() {
    var validator = SecurityConfig.sessionValidator(checker((type, sid) -> true));
    assertThat(validator.validate(jwt(null, 4L, null)).hasErrors()).isTrue();
    assertThat(validator.validate(jwt("APP", null, null)).hasErrors()).isTrue();
  }
}
