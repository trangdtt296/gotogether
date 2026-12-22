package vn.gotogether.users.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.users.dto.request.RegisterDeviceRequest;
import vn.gotogether.users.service.UserDeviceService;

@Tag(name = "App – Cài đặt")
@RestController
@AuthenticatedAccess
@RequiredArgsConstructor
public class AppDeviceController {

  private final UserDeviceService service;

  @Operation(summary = "Đăng ký mã nhận thông báo đẩy của máy này (APP-06, APP-42)")
  @PutMapping(ApiPaths.APP + "/me/device")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void register(@Valid @RequestBody RegisterDeviceRequest req) {
    service.register(CurrentPrincipal.accountId(), req);
  }

  @Operation(summary = "Gỡ mã nhận thông báo đẩy của máy này, vd khi đăng xuất (APP-42 A2)")
  @DeleteMapping(ApiPaths.APP + "/me/device/{deviceId}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void unregister(@PathVariable String deviceId) {
    service.unregister(CurrentPrincipal.accountId(), deviceId);
  }
}
