package vn.gotogether.operations.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.operations.dto.AdminTodoResponse;
import vn.gotogether.operations.dto.DueDataResponse;
import vn.gotogether.operations.service.DueDataService;
import vn.gotogether.operations.service.DueDataService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** Việc vận hành thay cho tác vụ tự chạy (QĐ-82): chỉ vai trò Quản trị (quyền ADM-22). */
@Tag(name = "Admin – Vận hành")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-22")
public class DueDataAdminController {

  private final DueDataService service;

  @Operation(summary = "Số dữ liệu đến hạn dọn và lần dọn gần nhất (ADM-22 luồng chính bước 4)")
  @GetMapping(ApiPaths.ADMIN + "/due-data")
  public DueDataResponse due() {
    return service.due();
  }

  @Operation(summary = "Dọn dữ liệu đến hạn (ADM-22 AC-02, BR-06)")
  @PostMapping(ApiPaths.ADMIN + "/due-data/clean")
  public DueDataResponse clean(HttpServletRequest request) {
    return service.clean(
        new Actor(
            String.valueOf(CurrentPrincipal.accountId()),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr()));
  }

  @Operation(summary = "Ô “Việc cần làm” của Dashboard (ADM-02 BR-06)")
  @GetMapping(ApiPaths.ADMIN + "/dashboard/todo")
  public AdminTodoResponse todo() {
    return service.todo();
  }
}
