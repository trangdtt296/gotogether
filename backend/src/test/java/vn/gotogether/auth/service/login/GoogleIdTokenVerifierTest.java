package vn.gotogether.auth.service.login;

import static org.assertj.core.api.Assertions.assertThat;

import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.RSAPublicKey;
import java.time.Instant;
import java.util.Date;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import vn.gotogether.auth.service.login.SocialTokenVerifier.SocialProfile;

/** APP-03 A1, V-09: xác minh ID token Google (khóa ký giả lập thay cho JWKS của Google). */
class GoogleIdTokenVerifierTest {

  private static final String CLIENT_ID = "123-web.apps.googleusercontent.com";

  private KeyPair keys;
  private GoogleIdTokenVerifier verifier;

  @BeforeEach
  void setUp() throws Exception {
    KeyPairGenerator gen = KeyPairGenerator.getInstance("RSA");
    gen.initialize(2048);
    keys = gen.generateKeyPair();
    NimbusJwtDecoder decoder =
        NimbusJwtDecoder.withPublicKey((RSAPublicKey) keys.getPublic()).build();
    verifier =
        new GoogleIdTokenVerifier(GoogleIdTokenVerifier.withValidator(decoder, List.of(CLIENT_ID)));
  }

  private String token(String issuer, String audience, Instant expiresAt) throws Exception {
    JWTClaimsSet claims =
        new JWTClaimsSet.Builder()
            .issuer(issuer)
            .audience(audience)
            .subject("1098765")
            .issueTime(Date.from(expiresAt.minusSeconds(3600)))
            .expirationTime(Date.from(expiresAt))
            .claim("email", "minhanh@gmail.com")
            .claim("email_verified", true)
            .claim("name", "Minh Anh")
            .claim("picture", "https://lh3.googleusercontent.com/a/x")
            .build();
    SignedJWT jwt = new SignedJWT(new JWSHeader(JWSAlgorithm.RS256), claims);
    jwt.sign(new RSASSASigner(keys.getPrivate()));
    return jwt.serialize();
  }

  @Test
  void validTokenReturnsGoogleProfile() throws Exception {
    SocialProfile p =
        verifier.verify(
            token("https://accounts.google.com", CLIENT_ID, Instant.now().plusSeconds(600)));
    assertThat(p).isNotNull();
    assertThat(p.subject()).isEqualTo("1098765");
    assertThat(p.email()).isEqualTo("minhanh@gmail.com");
    assertThat(p.emailVerified()).isTrue();
    assertThat(p.name()).isEqualTo("Minh Anh");
  }

  @Test
  void wrongAudienceIsRejected() throws Exception {
    assertThat(
            verifier.verify(
                token(
                    "https://accounts.google.com",
                    "app-khac.apps.googleusercontent.com",
                    Instant.now().plusSeconds(600))))
        .isNull();
  }

  @Test
  void wrongIssuerIsRejected() throws Exception {
    assertThat(
            verifier.verify(
                token("https://evil.example.com", CLIENT_ID, Instant.now().plusSeconds(600))))
        .isNull();
  }

  @Test
  void expiredTokenIsRejected() throws Exception {
    assertThat(
            verifier.verify(
                token("accounts.google.com", CLIENT_ID, Instant.now().minusSeconds(600))))
        .isNull();
  }

  @Test
  void garbageTokenIsRejected() {
    assertThat(verifier.verify("khong-phai-jwt")).isNull();
  }
}
