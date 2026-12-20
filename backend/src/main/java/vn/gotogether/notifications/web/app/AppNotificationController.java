package vn.gotogether.notifications.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.notifications.dto.response.AppNotificationList;
import vn.gotogether.notifications.service.AppNotificationService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "App – Thông báo")
@RestController
@RequiredArgsConstructor
public class AppNotificationController {

  private static final String BASE = ApiPaths.APP + "/me/notifications";

  private final AppNotificationService service;

  @AuthenticatedAccess
  @Operation(summary = "Hộp thông báo, mới nhất trước (APP-39)")
  @GetMapping(BASE)
  public AppNotificationList list(@RequestParam(required = false) Long before) {
    return service.list(CurrentPrincipal.accountId(), before);
  }

  @AuthenticatedAccess
  @Operation(summary = "Đánh dấu đã đọc một thông báo (APP-39 AC-01)")
  @PostMapping(BASE + "/{id}/read")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void read(@PathVariable long id) {
    service.markRead(CurrentPrincipal.accountId(), id);
  }

  @AuthenticatedAccess
  @Operation(summary = "Đọc hết (APP-39 AC-02)")
  @PostMapping(BASE + "/read-all")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void readAll() {
    service.markAllRead(CurrentPrincipal.accountId());
  }
}
