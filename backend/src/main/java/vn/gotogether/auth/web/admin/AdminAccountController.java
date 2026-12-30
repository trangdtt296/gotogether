package vn.gotogether.auth.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.ChangeAdminRoleRequest;
import vn.gotogether.auth.dto.request.InviteAdminRequest;
import vn.gotogether.auth.dto.response.AdminAccountResponse;
import vn.gotogether.auth.service.admin.AdminAccountService;
import vn.gotogether.auth.service.admin.AdminAccountService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-23 Tài khoản quản trị. Chỉ vai trò Quản trị. */
@Tag(name = "Admin – Tài khoản quản trị")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-23")
public class AdminAccountController {

  private static final String BASE = ApiPaths.ADMIN + "/accounts";

  private final AdminAccountService service;

  @Operation(summary = "Danh sách tài khoản quản trị (ADM-23 luồng chính bước 1)")
  @GetMapping(BASE)
  public List<AdminAccountResponse> list() {
    return service.list();
  }

  @Operation(summary = "Thêm tài khoản và gửi lời mời đặt mật khẩu (ADM-23 AC-01, V-01)")
  @PostMapping(BASE)
  @ResponseStatus(HttpStatus.CREATED)
  public AdminAccountResponse invite(
      @Valid @RequestBody InviteAdminRequest body, HttpServletRequest request) {
    return service.invite(body.email(), body.fullName(), body.role(), actor(request));
  }

  @Operation(summary = "Khóa tài khoản, đăng xuất ngay (ADM-23 A1, V-03, V-04)")
  @PostMapping(BASE + "/{id}/lock")
  public AdminAccountResponse lock(@PathVariable long id, HttpServletRequest request) {
    return service.lock(id, actor(request));
  }

  @Operation(summary = "Mở khóa tài khoản (ADM-23 A1)")
  @PostMapping(BASE + "/{id}/unlock")
  public AdminAccountResponse unlock(@PathVariable long id, HttpServletRequest request) {
    return service.unlock(id, actor(request));
  }

  @Operation(summary = "Đổi vai trò; tài khoản đó phải đăng nhập lại (ADM-23 A2, V-03, V-04)")
  @PutMapping(BASE + "/{id}/role")
  public AdminAccountResponse changeRole(
      @PathVariable long id,
      @Valid @RequestBody ChangeAdminRoleRequest body,
      HttpServletRequest request) {
    return service.changeRole(id, body.role(), actor(request));
  }

  @Operation(summary = "Gửi lại lời mời cho tài khoản chưa đặt mật khẩu")
  @PostMapping(BASE + "/{id}/resend-invite")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void resendInvite(@PathVariable long id, HttpServletRequest request) {
    service.resendInvite(id, actor(request));
  }

  @Operation(summary = "Xóa tài khoản, đăng xuất ngay (ADM-23 A3, V-03, V-04)")
  @DeleteMapping(BASE + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void delete(@PathVariable long id, HttpServletRequest request) {
    service.delete(id, actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        String.valueOf(CurrentPrincipal.accountId()),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
