package vn.gotogether.auth.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.AdminChangePasswordRequest;
import vn.gotogether.auth.dto.response.AdminMeResponse;
import vn.gotogether.auth.service.AdminSessionService;
import vn.gotogether.auth.service.admin.AdminPasswordService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Tài khoản và phiên của admin đang đăng nhập (ADM-01 BR-05, BR-06, A3). */
@Tag(name = "Admin – Tài khoản của tôi")
@RestController
@RequiredArgsConstructor
@AuthenticatedAccess
public class AdminMeController {

  private final AdminSessionService sessions;
  private final AdminPasswordService passwordService;

  @Operation(summary = "Tài khoản đang đăng nhập: email, tên, vai trò (ADM-01 BR-06)")
  @GetMapping(ApiPaths.ADMIN + "/me")
  public AdminMeResponse me() {
    return sessions.currentAccount(CurrentPrincipal.accountId());
  }

  @Operation(summary = "Đổi mật khẩu của tôi; các phiên khác bị đăng xuất (ADM-01 A3)")
  @PutMapping(ApiPaths.ADMIN + "/me/password")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void changePassword(
      @Valid @RequestBody AdminChangePasswordRequest body, HttpServletRequest request) {
    passwordService.change(
        CurrentPrincipal.accountId(),
        CurrentPrincipal.sessionId(),
        body.currentPassword(),
        body.newPassword(),
        AdminAuthController.client(request));
  }

  @Operation(summary = "Đăng xuất phiên hiện tại")
  @PostMapping(ApiPaths.ADMIN + "/session/logout")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void logout() {
    sessions.logout(CurrentPrincipal.sessionId());
  }
}
