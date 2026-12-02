package vn.gotogether.auth.service.login;

import java.util.List;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.IdentityProvider;

/**
 * {@link SocialTokenVerifier} của APP-03 A1 / A9.
 *
 * <ul>
 *   <li>Google: xác minh ID token thật ({@link GoogleIdTokenVerifier}) khi đã cấu hình {@code
 *       app.auth.google.client-ids} (biến môi trường {@code GOOGLE_CLIENT_IDS}).
 *   <li>Bật {@code app.auth.dev-stubs} (dev, test): nhận thêm token giả dạng {@code
 *       dev:<subject>:<email>[:<tên>]}, vd {@code dev:g-123:ban@gmail.com:Minh Anh}.
 *   <li>Còn lại (gồm Apple khi chưa cấu hình Sign in with Apple): từ chối với MSG-03-07.
 * </ul>
 *
 * <p>TODO(KAN-24, A9): xác minh ID token Apple (JWKS https://appleid.apple.com/auth/keys).
 */
@Component
class DefaultSocialTokenVerifier implements SocialTokenVerifier {

  static final String DEV_PREFIX = "dev:";

  private final boolean devStubs;
  private final GoogleIdTokenVerifier google;

  DefaultSocialTokenVerifier(
      @Value("${app.auth.dev-stubs:false}") boolean devStubs,
      @Value("${app.auth.google.client-ids:}") List<String> googleClientIds,
      @Value("${app.auth.google.jwk-set-uri:https://www.googleapis.com/oauth2/v3/certs}")
          String googleJwkSetUri) {
    this.devStubs = devStubs;
    List<String> ids =
        googleClientIds.stream().map(String::trim).filter(s -> !s.isEmpty()).toList();
    this.google = ids.isEmpty() ? null : new GoogleIdTokenVerifier(googleJwkSetUri, ids);
  }

  @Override
  public SocialProfile verify(IdentityProvider provider, String idToken) {
    if (idToken == null || idToken.isBlank()) {
      throw rejected();
    }
    if (idToken.startsWith(DEV_PREFIX)) {
      return verifyDev(provider, idToken);
    }
    if (provider == IdentityProvider.GOOGLE && google != null) {
      SocialProfile profile = google.verify(idToken);
      if (profile != null) {
        return profile;
      }
    }
    throw rejected();
  }

  private SocialProfile verifyDev(IdentityProvider provider, String idToken) {
    if (!devStubs) {
      throw rejected();
    }
    String[] parts = idToken.substring(DEV_PREFIX.length()).split(":", 3);
    if (parts.length < 2 || parts[0].isBlank()) {
      throw rejected();
    }
    String email = parts[1].isBlank() ? null : parts[1];
    String name = parts.length == 3 ? parts[2] : null;
    return new SocialProfile(provider.name() + "|" + parts[0], email, email != null, name, null);
  }

  private static BusinessException rejected() {
    // V-09: Google / Apple không xác thực được
    return new BusinessException(MsgCode.MSG_03_07, HttpStatus.UNAUTHORIZED);
  }
}
