package vn.gotogether.auth.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.AdminCheckLinkRequest;
import vn.gotogether.auth.dto.request.AdminForgotPasswordRequest;
import vn.gotogether.auth.dto.request.AdminLoginRequest;
import vn.gotogether.auth.dto.request.AdminResetPasswordRequest;
import vn.gotogether.auth.dto.request.AdminTotpRequest;
import vn.gotogether.auth.dto.request.RefreshTokenRequest;
import vn.gotogether.auth.dto.response.AdminLinkCheckResponse;
import vn.gotogether.auth.dto.response.AdminLoginResponse;
import vn.gotogether.auth.dto.response.AdminRefreshResponse;
import vn.gotogether.auth.service.AdminSessionService;
import vn.gotogether.auth.service.admin.AdminClient;
import vn.gotogether.auth.service.admin.AdminLoginService;
import vn.gotogether.auth.service.admin.AdminPasswordService;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/**
 * Đăng nhập Web admin (ADM-01): chưa có phiên nên nằm dưới {@code /auth/admin}. Web admin gọi qua
 * BFF (server Next), access token được giữ trong cookie HttpOnly.
 */
@Tag(name = "Admin – Đăng nhập")
@RestController
@RequiredArgsConstructor
public class AdminAuthController {

  static final String BASE = ApiPaths.AUTH + "/admin";

  private final AdminLoginService loginService;
  private final AdminPasswordService passwordService;
  private final AdminSessionService sessionService;

  @PublicAccess
  @Operation(summary = "Đăng nhập bằng Email và Mật khẩu (ADM-01 AC-01)")
  @PostMapping(BASE + "/login")
  public AdminLoginResponse login(
      @Valid @RequestBody AdminLoginRequest body, HttpServletRequest request) {
    return AdminLoginResponse.of(
        loginService.login(body.email(), body.password(), client(request)));
  }

  @PublicAccess
  @Operation(summary = "Nhập mã xác thực 2 bước (ADM-01 BR-04, V-04, A2)")
  @PostMapping(BASE + "/login/totp")
  public AdminLoginResponse verifyTotp(
      @Valid @RequestBody AdminTotpRequest body, HttpServletRequest request) {
    return AdminLoginResponse.of(
        loginService.verifyTotp(body.challengeToken(), body.code(), client(request)));
  }

  @PublicAccess
  @Operation(summary = "Đổi refresh token lấy access token mới (ADM-01 BR-05)")
  @PostMapping(BASE + "/refresh")
  public AdminRefreshResponse refresh(@Valid @RequestBody RefreshTokenRequest body) {
    return AdminRefreshResponse.of(sessionService.refresh(body.refreshToken()));
  }

  @PublicAccess
  @Operation(
      summary = "Quên mật khẩu: gửi link đặt lại nếu email là tài khoản quản trị (ADM-01 A1)")
  @PostMapping(BASE + "/password/forgot")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void forgotPassword(
      @Valid @RequestBody AdminForgotPasswordRequest body, HttpServletRequest request) {
    passwordService.requestReset(body.email(), client(request));
  }

  @PublicAccess
  @Operation(summary = "Đặt mật khẩu qua link quên mật khẩu / link mời (ADM-01 A1, A2)")
  @PostMapping(BASE + "/password/reset")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void resetPassword(
      @Valid @RequestBody AdminResetPasswordRequest body, HttpServletRequest request) {
    passwordService.resetWithToken(body.token(), body.newPassword(), client(request));
  }

  @PublicAccess
  @Operation(summary = "Kiểm tra link đặt mật khẩu còn dùng được khi mở trang (ADM-01 A1, A2)")
  @PostMapping(BASE + "/password/check")
  public AdminLinkCheckResponse checkPasswordLink(@Valid @RequestBody AdminCheckLinkRequest body) {
    return AdminLinkCheckResponse.of(passwordService.checkToken(body.token()));
  }

  /**
   * IP lấy bằng {@code getRemoteAddr()}: sau reverse proxy / BFF, Tomcat đã thay bằng IP trong
   * {@code X-Forwarded-For} khi proxy nằm trong danh sách tin cậy.
   */
  static AdminClient client(HttpServletRequest request) {
    return new AdminClient(request.getRemoteAddr(), request.getHeader(HttpHeaders.USER_AGENT));
  }
}
