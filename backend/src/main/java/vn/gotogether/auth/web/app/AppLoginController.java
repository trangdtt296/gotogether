package vn.gotogether.auth.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.dto.request.PasswordLoginRequest;
import vn.gotogether.auth.dto.request.SocialLoginRequest;
import vn.gotogether.auth.dto.response.ConsentDocumentResponse;
import vn.gotogether.auth.dto.response.LoginResponse;
import vn.gotogether.auth.dto.response.SessionTokensResponse;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.LoginOutcome;
import vn.gotogether.auth.service.login.PasswordLoginService;
import vn.gotogether.auth.service.login.SocialLoginService;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Đăng nhập app (APP-03): mật khẩu, Google, Apple. */
@Tag(name = "App – Đăng nhập")
@RestController
@RequiredArgsConstructor
public class AppLoginController {

  private final PasswordLoginService passwordLogin;
  private final SocialLoginService socialLogin;

  @PublicAccess
  @Operation(summary = "Đăng nhập bằng tên đăng nhập / email và mật khẩu (APP-03 AC-04, AC-13)")
  @PostMapping(ApiPaths.AUTH + "/login")
  public LoginResponse login(
      @Valid @RequestBody PasswordLoginRequest body, HttpServletRequest request) {
    LoginOutcome outcome =
        passwordLogin.login(
            body.identifier(),
            body.password(),
            Boolean.TRUE.equals(body.restoreAccount()),
            context(body.device(), body.attestationToken(), request));
    return toResponse(outcome);
  }

  @PublicAccess
  @Operation(summary = "Đăng nhập / đăng ký nhanh bằng Google hoặc Apple (APP-03 A1, A9, A10)")
  @PostMapping(ApiPaths.AUTH + "/login/social")
  public LoginResponse socialLogin(
      @Valid @RequestBody SocialLoginRequest body, HttpServletRequest request) {
    LoginOutcome outcome =
        socialLogin.login(
            body.provider(),
            body.idToken(),
            body.consentDocumentIds(),
            Boolean.TRUE.equals(body.restoreAccount()),
            context(body.device(), body.attestationToken(), request));
    return toResponse(outcome);
  }

  private static LoginContext context(
      LoginDeviceRequest device, String attestationToken, HttpServletRequest request) {
    return new LoginContext(
        new DeviceInfo(
            device.deviceId(), device.deviceName(), device.platform(), request.getRemoteAddr()),
        request.getHeader(HttpHeaders.USER_AGENT),
        attestationToken);
  }

  private static LoginResponse toResponse(LoginOutcome o) {
    IssuedSession s = o.session();
    SessionTokensResponse tokens =
        s == null
            ? null
            : new SessionTokensResponse(
                s.accessToken(),
                s.accessTokenExpiresAt(),
                s.refreshToken(),
                s.refreshTokenExpiresAt());
    return new LoginResponse(
        o.result().name(),
        tokens,
        o.profileCompleted(),
        o.newAccount(),
        o.restored(),
        o.purgeAfter(),
        o.consentDocuments().stream()
            .map(d -> new ConsentDocumentResponse(d.id(), d.type(), d.versionNo(), d.effectiveAt()))
            .toList());
  }
}
