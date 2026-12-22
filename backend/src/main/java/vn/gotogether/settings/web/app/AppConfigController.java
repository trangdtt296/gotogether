package vn.gotogether.settings.web.app;

import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.settings.domain.ClientPlatform;
import vn.gotogether.settings.dto.response.AppConfigResponse;
import vn.gotogether.settings.service.AppConfigService;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/**
 * Cấu hình hệ thống cho app: bảo trì, phiên bản, thời gian màn hình chờ, lịch gọi lại (APP-01
 * BR-11, APP-47). Không cần đăng nhập vì bảo trì và bắt buộc cập nhật chặn cả người chưa đăng nhập
 * (APP-47 BR-11).
 */
@RestController
@RequestMapping(ApiPaths.PUBLIC)
@RequiredArgsConstructor
public class AppConfigController {

  private final AppConfigService service;

  @PublicAccess
  @GetMapping("/app-config")
  public ResponseEntity<AppConfigResponse> get(@RequestParam ClientPlatform platform) {
    // Không cho trình duyệt / proxy giữ bản cũ: bật bảo trì phải có hiệu lực ở lần gọi kế tiếp
    return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.get(platform));
  }
}
