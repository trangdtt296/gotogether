package vn.gotogether.auth.web.publicweb;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.WebDeletionCodeRequest;
import vn.gotogether.auth.dto.request.WebDeletionConfirmRequest;
import vn.gotogether.auth.dto.request.WebDeletionVerifyRequest;
import vn.gotogether.auth.dto.response.WebDeletionCodeResponse;
import vn.gotogether.auth.dto.response.WebDeletionResult;
import vn.gotogether.auth.dto.response.WebDeletionSummary;
import vn.gotogether.auth.dto.response.WebDeletionSummary.WebDeletionGroup;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.account.WebAccountDeletionService;
import vn.gotogether.auth.service.account.WebAccountDeletionService.Verified;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Trang công khai yêu cầu xóa tài khoản (ADM-24). */
@Tag(name = "Trang công khai – Xóa tài khoản")
@RestController
@RequiredArgsConstructor
public class PublicAccountDeletionController {

  private static final String BASE = ApiPaths.PUBLIC + "/account-deletion";

  private final WebAccountDeletionService deletions;

  @PublicAccess
  @Operation(summary = "Gửi mã xác nhận xóa tài khoản (ADM-24 AC-01)")
  @PostMapping(BASE + "/code")
  public WebDeletionCodeResponse sendWebDeletionCode(
      @Valid @RequestBody WebDeletionCodeRequest body, HttpServletRequest request) {
    SentOtp sent = deletions.sendCode(body.email(), context(request));
    return new WebDeletionCodeResponse(
        Duration.between(sent.sentAt(), sent.expiresAt()).toMinutes(),
        Duration.between(sent.sentAt(), sent.resendAvailableAt()).toSeconds());
  }

  @PublicAccess
  @Operation(summary = "Kiểm tra mã, trả tóm tắt tài khoản (ADM-24 luồng chính bước 3, 4)")
  @PostMapping(BASE + "/verify")
  public WebDeletionSummary verifyWebDeletionCode(
      @Valid @RequestBody WebDeletionVerifyRequest body) {
    Verified v = deletions.verify(body.email(), body.code());
    return new WebDeletionSummary(
        v.token(),
        v.username(),
        v.groups().stream().map(g -> new WebDeletionGroup(g.name(), g.leader())).toList(),
        v.purgeAfter());
  }

  @PublicAccess
  @Operation(summary = "Xác nhận xóa tài khoản (ADM-24 AC-02)")
  @PostMapping(BASE + "/confirm")
  public WebDeletionResult confirmWebDeletion(
      @Valid @RequestBody WebDeletionConfirmRequest body, HttpServletRequest request) {
    return new WebDeletionResult(deletions.confirm(body.token(), context(request)));
  }

  private static LoginContext context(HttpServletRequest request) {
    return new LoginContext(
        new DeviceInfo(null, null, null, request.getRemoteAddr()),
        request.getHeader(HttpHeaders.USER_AGENT),
        null);
  }
}
