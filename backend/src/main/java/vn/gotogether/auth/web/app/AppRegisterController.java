package vn.gotogether.auth.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.CancelRegisterRequest;
import vn.gotogether.auth.dto.request.CheckUsernameRequest;
import vn.gotogether.auth.dto.request.CompleteRegisterRequest;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.dto.request.RegisterEmailRequest;
import vn.gotogether.auth.dto.response.CheckUsernameResponse;
import vn.gotogether.auth.dto.response.LoginResponse;
import vn.gotogether.auth.dto.response.RegisterEmailResponse;
import vn.gotogether.auth.dto.response.SessionTokensResponse;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.register.RegisterAccountService;
import vn.gotogether.auth.service.register.RegisterAccountService.RegisteredAccount;
import vn.gotogether.auth.service.register.RegisterEmailService;
import vn.gotogether.auth.service.register.RegisterEmailService.RegisterEmailResult;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Đăng ký tài khoản bằng email (APP-49 bước 1, APP-52 bước 2, QĐ-42). */
@Tag(name = "App – Đăng ký")
@RestController
@RequiredArgsConstructor
public class AppRegisterController {

  private final RegisterEmailService registerEmail;
  private final RegisterAccountService registerAccount;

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

  @PublicAccess
  @Operation(summary = "Đăng ký bước 2: báo sớm tên đăng nhập còn trống (APP-52 AC-02)")
  @PostMapping(ApiPaths.AUTH + "/register/username/check")
  public CheckUsernameResponse checkUsername(
      @Valid @RequestBody CheckUsernameRequest body, HttpServletRequest request) {
    registerAccount.checkUsername(body.username(), deviceOf(body.device(), request));
    return new CheckUsernameResponse(body.username(), true);
  }

  @PublicAccess
  @Operation(summary = "Đăng ký bước 2: hoàn tất, tạo tài khoản và đăng nhập (APP-52 AC-05)")
  @PostMapping(ApiPaths.AUTH + "/register/complete")
  public LoginResponse complete(
      @Valid @RequestBody CompleteRegisterRequest body, HttpServletRequest request) {
    RegisteredAccount registered =
        registerAccount.complete(
            body.verificationToken(),
            body.username(),
            body.password(),
            deviceOf(body.device(), request));
    IssuedSession s = registered.session();
    // Tài khoản mới chưa có hồ sơ: app chuyển APP-05 (BR-08 của APP-03)
    return new LoginResponse(
        "SUCCESS",
        new SessionTokensResponse(
            s.accessToken(), s.accessTokenExpiresAt(), s.refreshToken(), s.refreshTokenExpiresAt()),
        registered.account().profileCompleted(),
        true,
        false,
        null,
        List.of());
  }

  @PublicAccess
  @Operation(summary = "Đăng ký bước 2: thoát, hủy phiên đăng ký (APP-52 A2)")
  @PostMapping(ApiPaths.AUTH + "/register/cancel")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void cancel(@Valid @RequestBody CancelRegisterRequest body) {
    registerAccount.cancel(body.verificationToken());
  }

  private static DeviceInfo deviceOf(LoginDeviceRequest d, HttpServletRequest request) {
    return new DeviceInfo(d.deviceId(), d.deviceName(), d.platform(), request.getRemoteAddr());
  }
}
