package vn.gotogether.stamps.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.response.AlbumResponse;
import vn.gotogether.stamps.service.AlbumService;

@Tag(name = "App – Hộ chiếu")
@RestController
@RequiredArgsConstructor
public class AppAlbumController {

  private final AlbumService album;

  @AuthenticatedAccess
  @Operation(summary = "Album ảnh nhóm theo mùa (APP-24)")
  @GetMapping(ApiPaths.APP + "/groups/{groupId}/album")
  public AlbumResponse album(
      @PathVariable long groupId, @RequestParam(required = false) Long seasonId) {
    return album.album(CurrentPrincipal.accountId(), groupId, seasonId);
  }

  /** Ảnh riêng tư (NFR-06): chỉ phát qua API có đăng nhập, không có địa chỉ công khai. */
  @AuthenticatedAccess
  @Operation(summary = "Ảnh kép trong album, thu nhỏ hoặc gốc (APP-24)")
  @GetMapping(ApiPaths.APP + "/groups/{groupId}/album/photos/{completionId}")
  public ResponseEntity<byte[]> photo(
      @PathVariable long groupId,
      @PathVariable long completionId,
      @RequestParam(defaultValue = "false") boolean thumb) {
    var photo = album.photo(CurrentPrincipal.accountId(), groupId, completionId, thumb);
    return ResponseEntity.ok()
        .cacheControl(CacheControl.maxAge(Duration.ofHours(1)).cachePrivate())
        .contentType(MediaType.parseMediaType(photo.contentType()))
        .body(photo.bytes());
  }
}
