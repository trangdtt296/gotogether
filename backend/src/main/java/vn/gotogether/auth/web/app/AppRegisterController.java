package vn.gotogether.auth.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.dto.request.RegisterEmailRequest;
import vn.gotogether.auth.dto.response.RegisterEmailResponse;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.register.RegisterEmailService;
import vn.gotogether.auth.service.register.RegisterEmailService.RegisterEmailResult;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Đăng ký tài khoản bằng email (APP-49, QĐ-42). */
@Tag(name = "App – Đăng ký")
@RestController
@RequiredArgsConstructor
public class AppRegisterController {

  private final RegisterEmailService registerEmail;

  @PublicAccess
  @Operation(summary = "Đăng ký bước 1: gửi mã xác nhận email (APP-49 AC-06)")
  @PostMapping(ApiPaths.AUTH + "/register/email")
  public RegisterEmailResponse sendEmailCode(
      @Valid @RequestBody RegisterEmailRequest body, HttpServletRequest request) {
    LoginDeviceRequest d = body.device();
    RegisterEmailResult result =
        registerEmail.sendCode(
            body.email(),
            body.acceptTerms(),
            body.acceptSensitiveData(),
            new DeviceInfo(d.deviceId(), d.deviceName(), d.platform(), request.getRemoteAddr()));
    return new RegisterEmailResponse(
        result.email(),
        result.otp().sentAt(),
        result.otp().expiresAt(),
        result.otp().resendAvailableAt());
  }
}
