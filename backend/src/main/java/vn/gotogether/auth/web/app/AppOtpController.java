package vn.gotogether.auth.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.Locale;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.dto.request.OtpFlow;
import vn.gotogether.auth.dto.request.ResendOtpRequest;
import vn.gotogether.auth.dto.request.VerifyOtpRequest;
import vn.gotogether.auth.dto.response.ResendOtpResponse;
import vn.gotogether.auth.dto.response.VerifyOtpResponse;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpVerificationService;
import vn.gotogether.auth.service.otp.OtpVerificationService.IssuedVerification;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Nhập mã OTP email, dùng chung cho đăng ký và đặt lại mật khẩu (APP-04). */
@Tag(name = "App – Mã OTP")
@RestController
@RequiredArgsConstructor
public class AppOtpController {

  private final OtpVerificationService otpVerification;

  @PublicAccess
  @Operation(
      summary = "Kiểm tra mã OTP, cấp phiên đăng ký / đặt lại mật khẩu (APP-04 AC-01, AC-03)")
  @PostMapping(ApiPaths.AUTH + "/otp/verify")
  public VerifyOtpResponse verify(@Valid @RequestBody VerifyOtpRequest body) {
    IssuedVerification issued =
        otpVerification.verify(body.email(), body.flow().purpose(), body.code());
    return new VerifyOtpResponse(body.flow(), issued.token(), issued.expiresAt());
  }

  @PublicAccess
  @Operation(summary = "Gửi lại mã OTP tới cùng email, cùng mục đích (APP-04 AC-04)")
  @PostMapping(ApiPaths.AUTH + "/otp/resend")
  public ResendOtpResponse resend(
      @Valid @RequestBody ResendOtpRequest body, HttpServletRequest request) {
    LoginDeviceRequest d = body.device();
    OtpFlow flow = body.flow();
    String email = body.email().strip().toLowerCase(Locale.ROOT);
    SentOtp sent =
        otpVerification.resend(
            email,
            flow.purpose(),
            new DeviceInfo(d.deviceId(), d.deviceName(), d.platform(), request.getRemoteAddr()));
    return new ResendOtpResponse(email, sent.sentAt(), sent.expiresAt(), sent.resendAvailableAt());
  }
}
