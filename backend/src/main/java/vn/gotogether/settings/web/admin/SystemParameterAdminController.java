package vn.gotogether.settings.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.settings.dto.request.UpdateSystemParametersRequest;
import vn.gotogether.settings.dto.response.SystemParametersResponse;
import vn.gotogether.settings.service.SystemParameterAdminService;
import vn.gotogether.settings.service.SystemParameterAdminService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-22 Tham số hệ thống: chỉ vai trò Quản trị (BR-01). */
@Tag(name = "Admin – Tham số hệ thống")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-22")
public class SystemParameterAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/system-parameters";

  private final SystemParameterAdminService service;

  @Operation(summary = "Bảng tham số và danh sách từ (ADM-22 luồng chính bước 1)")
  @GetMapping(BASE)
  public SystemParametersResponse get() {
    return service.get();
  }

  @Operation(summary = "Lưu thay đổi, ghi nhật ký cũ → mới (ADM-22 AC-01, V-01, BR-04)")
  @PutMapping(BASE)
  public SystemParametersResponse update(
      @Valid @RequestBody UpdateSystemParametersRequest body, HttpServletRequest request) {
    return service.update(
        body,
        new Actor(
            String.valueOf(CurrentPrincipal.accountId()),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr()));
  }
}
