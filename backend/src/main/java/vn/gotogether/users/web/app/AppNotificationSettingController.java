package vn.gotogether.users.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.users.dto.request.NotificationSettingsRequest;
import vn.gotogether.users.dto.response.NotificationSettingsResponse;
import vn.gotogether.users.service.NotificationSettingService;

@Tag(name = "App – Cài đặt")
@RestController
@AuthenticatedAccess
@RequiredArgsConstructor
public class AppNotificationSettingController {

  private final NotificationSettingService service;

  @Operation(summary = "4 công tắc thông báo (APP-42 BR-01)")
  @GetMapping(ApiPaths.APP + "/me/notification-settings")
  public NotificationSettingsResponse get() {
    return service.get(CurrentPrincipal.accountId());
  }

  @Operation(summary = "Lưu ngay khi gạt công tắc (APP-42 AC-01)")
  @PutMapping(ApiPaths.APP + "/me/notification-settings")
  public NotificationSettingsResponse update(@Valid @RequestBody NotificationSettingsRequest req) {
    return service.update(CurrentPrincipal.accountId(), req);
  }
}
