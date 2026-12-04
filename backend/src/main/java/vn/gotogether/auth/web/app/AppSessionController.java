package vn.gotogether.auth.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.RefreshTokenRequest;
import vn.gotogether.auth.dto.response.SessionTokensResponse;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Làm mới và kết thúc phiên đăng nhập app. Đăng nhập / đăng ký làm ở APP-03, APP-52. */
@Tag(name = "App – Phiên đăng nhập")
@RestController
@RequiredArgsConstructor
public class AppSessionController {

  private final AppSessionService sessions;

  @PublicAccess
  @Operation(summary = "Đổi refresh token lấy cặp token mới (APP-03 BR-09)")
  @PostMapping(ApiPaths.AUTH + "/refresh")
  public SessionTokensResponse refresh(
      @Valid @RequestBody RefreshTokenRequest body, HttpServletRequest request) {
    return toResponse(sessions.refresh(body.refreshToken(), ClientRequests.ipAddress(request)));
  }

  @AuthenticatedAccess
  @Operation(summary = "Đăng xuất thiết bị hiện tại (APP-42)")
  @PostMapping(ApiPaths.APP + "/auth/logout")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void logout() {
    sessions.logout(CurrentPrincipal.accountId(), CurrentPrincipal.sessionId());
  }

  private static SessionTokensResponse toResponse(IssuedSession s) {
    return new SessionTokensResponse(
        s.accessToken(), s.accessTokenExpiresAt(), s.refreshToken(), s.refreshTokenExpiresAt());
  }
}
