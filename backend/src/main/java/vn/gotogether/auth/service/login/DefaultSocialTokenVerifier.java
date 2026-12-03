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
 *   <li>Apple: xác minh ID token thật ({@link AppleIdTokenVerifier}) khi đã cấu hình {@code
 *       app.auth.apple.client-ids} (biến môi trường {@code APPLE_CLIENT_IDS}, KAN-16).
 *   <li>Bật {@code app.auth.dev-stubs} (dev, test): nhận thêm token giả dạng {@code
 *       dev:<subject>:<email>[:<tên>]}, vd {@code dev:g-123:ban@gmail.com:Minh Anh}.
 *   <li>Còn lại (nhà cung cấp chưa cấu hình): từ chối với MSG-03-07.
 * </ul>
 */
@Component
class DefaultSocialTokenVerifier implements SocialTokenVerifier {

  static final String DEV_PREFIX = "dev:";

  private final boolean devStubs;
  private final GoogleIdTokenVerifier google;
  private final AppleIdTokenVerifier apple;

  DefaultSocialTokenVerifier(
      @Value("${app.auth.dev-stubs:false}") boolean devStubs,
      @Value("${app.auth.google.client-ids:}") List<String> googleClientIds,
      @Value("${app.auth.google.jwk-set-uri:https://www.googleapis.com/oauth2/v3/certs}")
          String googleJwkSetUri,
      @Value("${app.auth.apple.client-ids:}") List<String> appleClientIds,
      @Value("${app.auth.apple.jwk-set-uri:https://appleid.apple.com/auth/keys}")
          String appleJwkSetUri) {
    this.devStubs = devStubs;
    List<String> googleIds = clean(googleClientIds);
    this.google =
        googleIds.isEmpty() ? null : new GoogleIdTokenVerifier(googleJwkSetUri, googleIds);
    List<String> appleIds = clean(appleClientIds);
    this.apple = appleIds.isEmpty() ? null : new AppleIdTokenVerifier(appleJwkSetUri, appleIds);
  }

  private static List<String> clean(List<String> ids) {
    return ids.stream().map(String::trim).filter(s -> !s.isEmpty()).toList();
  }

  @Override
  public SocialProfile verify(IdentityProvider provider, String idToken) {
    if (idToken == null || idToken.isBlank()) {
      throw rejected();
    }
    if (idToken.startsWith(DEV_PREFIX)) {
      return verifyDev(provider, idToken);
    }
    SocialProfile profile =
        switch (provider) {
          case GOOGLE -> google == null ? null : google.verify(idToken);
          case APPLE -> apple == null ? null : apple.verify(idToken);
        };
    if (profile == null) {
      throw rejected();
    }
    return profile;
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
