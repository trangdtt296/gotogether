package vn.gotogether.stamps.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.response.StampDetailResponse;
import vn.gotogether.stamps.service.StampDetailService;

@Tag(name = "App – Hộ chiếu")
@RestController
@RequiredArgsConstructor
public class AppStampController {

  private final StampDetailService stamps;
  private final FileStorage storage;

  @AuthenticatedAccess
  @Operation(summary = "Chi tiết tem (APP-23)")
  @GetMapping(ApiPaths.APP + "/stamps/{missionId}")
  public StampDetailResponse detail(@PathVariable long missionId) {
    return stamps.detail(CurrentPrincipal.accountId(), missionId);
  }

  /**
   * Ảnh kép là ảnh riêng tư (NFR-06): chỉ phát qua API có đăng nhập, không có địa chỉ công khai.
   */
  @AuthenticatedAccess
  @Operation(summary = "Ảnh kép của tem (APP-23)")
  @GetMapping(ApiPaths.APP + "/stamps/{missionId}/photo")
  public ResponseEntity<InputStreamResource> photo(@PathVariable long missionId) {
    String key = stamps.photoKey(CurrentPrincipal.accountId(), missionId);
    MediaType type =
        key.endsWith(".png")
            ? MediaType.IMAGE_PNG
            : key.endsWith(".heic") ? MediaType.parseMediaType("image/heic") : MediaType.IMAGE_JPEG;
    return ResponseEntity.ok()
        .cacheControl(CacheControl.maxAge(Duration.ofHours(1)).cachePrivate())
        .contentType(type)
        .body(new InputStreamResource(storage.read(key)));
  }
}
