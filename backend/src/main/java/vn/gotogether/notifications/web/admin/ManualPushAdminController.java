package vn.gotogether.notifications.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.notifications.dto.request.ManualPushRequest;
import vn.gotogether.notifications.dto.response.ManualPushPreview;
import vn.gotogether.notifications.dto.response.ManualPushRow;
import vn.gotogether.notifications.service.ManualPushService;
import vn.gotogether.notifications.service.ManualPushService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-21 Thông báo đẩy: vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Thông báo đẩy")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-21")
public class ManualPushAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/notifications";

  private final ManualPushService service;

  @Operation(summary = "Lịch sử gửi thủ công, mới nhất trước (ADM-21 luồng chính 4)")
  @GetMapping(BASE)
  public PageResponse<ManualPushRow> history(
      @RequestParam(defaultValue = "1") int page, @RequestParam(defaultValue = "10") int size) {
    return service.history(page, size);
  }

  @Operation(summary = "Kiểm tra và đếm người nhận dự kiến, chưa gửi (ADM-21 MSG-A21-01)")
  @PostMapping(BASE + "/preview")
  public ManualPushPreview preview(@Valid @RequestBody ManualPushRequest body) {
    return service.preview(body);
  }

  @Operation(summary = "Gửi ngay (ADM-21 AC-01)")
  @PostMapping(BASE)
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void send(@Valid @RequestBody ManualPushRequest body, HttpServletRequest request) {
    service.send(
        body,
        new Actor(
            String.valueOf(CurrentPrincipal.accountId()),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr()));
  }
}
