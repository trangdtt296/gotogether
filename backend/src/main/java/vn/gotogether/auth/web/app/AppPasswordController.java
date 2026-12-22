package vn.gotogether.auth.web.app;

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
import vn.gotogether.auth.dto.request.CancelResetPasswordRequest;
import vn.gotogether.auth.dto.request.ForgotPasswordRequest;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.dto.request.ResetPasswordRequest;
import vn.gotogether.auth.dto.response.ForgotPasswordResponse;
import vn.gotogether.auth.dto.response.ResetPasswordResponse;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.password.PasswordResetService;
import vn.gotogether.auth.service.password.PasswordResetService.ForgotResult;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Quên mật khẩu (APP-48) và đặt mật khẩu mới (APP-50). */
@Tag(name = "App – Quên mật khẩu")
@RestController
@RequiredArgsConstructor
public class AppPasswordController {

  private final PasswordResetService passwordReset;

  @PublicAccess
  @Operation(summary = "Gửi mã đặt lại mật khẩu (APP-48 AC-02)")
  @PostMapping(ApiPaths.AUTH + "/password/forgot")
  public ForgotPasswordResponse forgot(
      @Valid @RequestBody ForgotPasswordRequest body, HttpServletRequest request) {
    ForgotResult result = passwordReset.sendCode(body.email(), context(body.device(), request));
    return new ForgotPasswordResponse(
        result.email(),
        result.otp().sentAt(),
        result.otp().expiresAt(),
        result.otp().resendAvailableAt());
  }

  @PublicAccess
  @Operation(summary = "Đặt mật khẩu mới bằng phiên đặt lại (APP-50 AC-03)")
  @PostMapping(ApiPaths.AUTH + "/password/reset")
  public ResetPasswordResponse reset(
      @Valid @RequestBody ResetPasswordRequest body, HttpServletRequest request) {
    boolean created =
        passwordReset.reset(body.resetToken(), body.password(), context(body.device(), request));
    return new ResetPasswordResponse(created);
  }

  @PublicAccess
  @Operation(summary = "Hủy phiên đặt lại mật khẩu (APP-50 A1)")
  @PostMapping(ApiPaths.AUTH + "/password/reset/cancel")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void cancel(@Valid @RequestBody CancelResetPasswordRequest body) {
    passwordReset.cancel(body.resetToken());
  }

  private static LoginContext context(LoginDeviceRequest device, HttpServletRequest request) {
    return new LoginContext(
        ClientRequests.device(device, request), request.getHeader(HttpHeaders.USER_AGENT), null);
  }
}
