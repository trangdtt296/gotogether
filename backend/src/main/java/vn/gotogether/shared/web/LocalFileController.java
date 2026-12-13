package vn.gotogether.shared.web;

import io.swagger.v3.oas.annotations.Hidden;
import java.io.UncheckedIOException;
import java.nio.file.NoSuchFileException;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.storage.FileStorage;

/**
 * Phát ảnh công khai lưu ở thư mục local, thay cho CDN ở máy dev. Không nằm trong contract OpenAPI
 * vì chỉ có khi {@code app.storage.mode=local} và bật {@code app.storage.serve-local-files}.
 */
@Hidden
@PublicAccess
@RestController
@RequiredArgsConstructor
@ConditionalOnExpression(
    "'${app.storage.mode:local}' == 'local' and ${app.storage.serve-local-files:false}")
public class LocalFileController {

  private final FileStorage storage;

  @GetMapping(ApiPaths.PUBLIC_FILES + "/{*path}")
  public ResponseEntity<InputStreamResource> get(@PathVariable String path) {
    String key = path.substring(1);
    // Chỉ ảnh công khai; khóa sai dạng (vd có "..") cũng coi như không có
    if (!FileStorage.isPublic(key) || key.contains("..")) {
      throw new NotFoundException("Không tìm thấy ảnh.");
    }
    try {
      return ResponseEntity.ok()
          .contentType(contentType(key))
          .body(new InputStreamResource(storage.read(key)));
    } catch (UncheckedIOException e) {
      if (e.getCause() instanceof NoSuchFileException) {
        throw new NotFoundException("Không tìm thấy ảnh.");
      }
      throw e;
    } catch (IllegalArgumentException e) {
      throw new NotFoundException("Không tìm thấy ảnh.");
    }
  }

  private static MediaType contentType(String key) {
    if (key.endsWith(".png")) {
      return MediaType.IMAGE_PNG;
    }
    return key.endsWith(".heic") ? MediaType.parseMediaType("image/heic") : MediaType.IMAGE_JPEG;
  }
}
