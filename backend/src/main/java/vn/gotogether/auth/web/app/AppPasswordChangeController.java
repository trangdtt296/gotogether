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
import vn.gotogether.auth.dto.request.ChangePasswordRequest;
import vn.gotogether.auth.dto.response.SessionTokensResponse;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.password.PasswordChangeService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Đổi mật khẩu khi đang đăng nhập (APP-51). */
@Tag(name = "App – Đổi mật khẩu")
@RestController
@AuthenticatedAccess
@RequiredArgsConstructor
public class AppPasswordChangeController {

  private final PasswordChangeService passwordChange;

  @Operation(summary = "Đổi mật khẩu, cấp lại phiên cho thiết bị hiện tại (APP-51 AC-04)")
  @PostMapping(ApiPaths.APP + "/me/password")
  public SessionTokensResponse change(
      @Valid @RequestBody ChangePasswordRequest body, HttpServletRequest request) {
    LoginContext ctx =
        new LoginContext(
            ClientRequests.device(body.device(), request),
            request.getHeader(HttpHeaders.USER_AGENT),
            null);
    IssuedSession s =
        passwordChange.change(
            CurrentPrincipal.accountId(),
            CurrentPrincipal.sessionId(),
            body.currentPassword(),
            body.newPassword(),
            ctx);
    return new SessionTokensResponse(
        s.accessToken(), s.accessTokenExpiresAt(), s.refreshToken(), s.refreshTokenExpiresAt());
  }
}
