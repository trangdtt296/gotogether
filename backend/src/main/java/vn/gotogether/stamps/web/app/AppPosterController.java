package vn.gotogether.stamps.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.request.PosterSettingRequest;
import vn.gotogether.stamps.dto.response.PosterResponse;
import vn.gotogether.stamps.service.PosterService;

@Tag(name = "App – Hộ chiếu")
@RestController
@RequiredArgsConstructor
public class AppPosterController {

  private final PosterService posters;

  @AuthenticatedAccess
  @Operation(summary = "Poster cuối mùa của tôi ở một thành phố (APP-25)")
  @GetMapping(ApiPaths.APP + "/poster")
  public PosterResponse poster(
      @RequestParam long cityId, @RequestParam(required = false) Long seasonId) {
    return posters.poster(CurrentPrincipal.accountId(), cityId, seasonId);
  }

  @AuthenticatedAccess
  @Operation(summary = "Lưu khổ và ảnh của poster, chỉ của người dùng hiện tại (APP-25)")
  @PutMapping(ApiPaths.APP + "/poster/settings")
  public PosterResponse saveSetting(@Valid @RequestBody PosterSettingRequest request) {
    return posters.saveSetting(CurrentPrincipal.accountId(), request);
  }

  /** Ảnh riêng tư (NFR-06): chỉ phát qua API có đăng nhập, chỉ cho chủ tem. */
  @AuthenticatedAccess
  @Operation(summary = "Ảnh kép của một tem dùng cho poster (APP-25)")
  @GetMapping(ApiPaths.APP + "/poster/photos/{stampId}")
  public ResponseEntity<byte[]> photo(
      @PathVariable long stampId, @RequestParam(defaultValue = "false") boolean thumb) {
    var photo = posters.photo(CurrentPrincipal.accountId(), stampId, thumb);
    return ResponseEntity.ok()
        .cacheControl(CacheControl.maxAge(Duration.ofHours(1)).cachePrivate())
        .contentType(MediaType.parseMediaType(photo.contentType()))
        .body(photo.bytes());
  }
}
