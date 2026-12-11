package vn.gotogether.auth.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.DeleteAccountRequest;
import vn.gotogether.auth.dto.request.DeviceOnlyRequest;
import vn.gotogether.auth.dto.request.LinkGoogleRequest;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.dto.response.ResendOtpResponse;
import vn.gotogether.auth.service.account.AccountDeletionService;
import vn.gotogether.auth.service.account.IdentityLinkService;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "App – Cài đặt")
@RestController
@AuthenticatedAccess
@RequiredArgsConstructor
public class AppAccountSecurityController {

  private final IdentityLinkService identityLinks;
  private final AccountDeletionService accountDeletion;

  @Operation(summary = "Liên kết Google (APP-42 AC-02)")
  @PostMapping(ApiPaths.APP + "/me/identities/google")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void linkGoogle(@Valid @RequestBody LinkGoogleRequest body, HttpServletRequest request) {
    identityLinks.linkGoogle(
        CurrentPrincipal.accountId(), body.idToken(), context(body.device(), request));
  }

  @Operation(summary = "Hủy liên kết Google (APP-42 AC-05)")
  @DeleteMapping(ApiPaths.APP + "/me/identities/google")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void unlinkGoogle(HttpServletRequest request) {
    identityLinks.unlinkGoogle(CurrentPrincipal.accountId(), context(null, request));
  }

  @Operation(summary = "Gửi mã xác thực lại để xóa tài khoản chưa có mật khẩu (APP-42 BR-10)")
  @PostMapping(ApiPaths.APP + "/me/deletion/otp")
  public ResendOtpResponse sendDeletionOtp(
      @Valid @RequestBody DeviceOnlyRequest body, HttpServletRequest request) {
    SentOtp sent =
        accountDeletion.sendOtp(
            CurrentPrincipal.accountId(), ClientRequests.device(body.device(), request));
    return new ResendOtpResponse(null, sent.sentAt(), sent.expiresAt(), sent.resendAvailableAt());
  }

  @Operation(summary = "Xác nhận xóa tài khoản, chờ xóa 30 ngày (APP-42 AC-12)")
  @PostMapping(ApiPaths.APP + "/me/deletion")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void delete(@Valid @RequestBody DeleteAccountRequest body, HttpServletRequest request) {
    accountDeletion.delete(
        CurrentPrincipal.accountId(),
        body.password(),
        body.code(),
        context(body.device(), request));
  }

  private static LoginContext context(LoginDeviceRequest device, HttpServletRequest request) {
    return new LoginContext(
        ClientRequests.device(device, request), request.getHeader(HttpHeaders.USER_AGENT), null);
  }
}
