package vn.gotogether.users.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.dto.response.AccountSummaryResponse;
import vn.gotogether.users.repository.AppUserRepository;

/** Thông tin tài khoản cho màn Cài đặt (APP-42). */
@Tag(name = "App – Cài đặt")
@RestController
@AuthenticatedAccess
@RequiredArgsConstructor
public class AppAccountController {

  private final AppUserRepository users;

  @Operation(summary = "Tên đăng nhập, email, đã có mật khẩu chưa (APP-42 STT 2, BR-09)")
  @GetMapping(ApiPaths.APP + "/me/account")
  @Transactional(readOnly = true)
  public AccountSummaryResponse account() {
    return users
        .findById(CurrentPrincipal.accountId())
        .filter(u -> u.getStatus() != AccountStatus.DELETED)
        .map(
            u ->
                new AccountSummaryResponse(
                    u.getUsername(), u.getEmail(), u.getPasswordHash() != null))
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
  }
}
