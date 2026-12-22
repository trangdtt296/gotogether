package vn.gotogether.shared.storage;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.web.ApiPaths;

/**
 * Lưu file vào thư mục local (app.storage.local-dir) – dùng cho dev.
 *
 * <p>Chưa có CDN mà bật {@code app.storage.serve-local-files} thì {@link #publicUrl} trả địa chỉ
 * của {@code LocalFileController} theo đúng tên máy chủ mà client đang gọi, nên iOS Simulator, máy
 * ảo Android và điện thoại thật đều mở được mà không cần cấu hình thêm.
 */
@Component
@ConditionalOnProperty(name = "app.storage.mode", havingValue = "local", matchIfMissing = true)
public class LocalFileStorage implements FileStorage {

  private final AppProperties.Storage props;
  private final Path root;

  private final boolean serveLocalFiles;

  public LocalFileStorage(
      AppProperties props,
      @Value("${app.storage.serve-local-files:false}") boolean serveLocalFiles) {
    this.serveLocalFiles = serveLocalFiles;
    this.props = props.storage();
    this.root = Path.of(this.props.localDir()).toAbsolutePath().normalize();
  }

  @Override
  public String save(String key, InputStream content, long size, String contentType) {
    StorageKeys.requireWithinLimit(size, props.maxObjectSize());
    Path target = resolve(key);
    try {
      Files.createDirectories(target.getParent());
      Files.copy(content, target, StandardCopyOption.REPLACE_EXISTING);
      return key;
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  @Override
  public InputStream read(String key) {
    try {
      return Files.newInputStream(resolve(key));
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  @Override
  public void delete(String key) {
    try {
      Files.deleteIfExists(resolve(key));
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  @Override
  public Optional<String> publicUrl(String key) {
    Optional<String> cdn = StorageKeys.publicUrl(props.publicBaseUrl(), key);
    if (cdn.isPresent()
        || !serveLocalFiles
        || !FileStorage.isPublic(key)
        || RequestContextHolder.getRequestAttributes() == null) {
      return cdn;
    }
    return Optional.of(
        ServletUriComponentsBuilder.fromCurrentContextPath()
            .path(ApiPaths.PUBLIC_FILES + "/" + StorageKeys.requireValid(key))
            .toUriString());
  }

  private Path resolve(String key) {
    Path p = root.resolve(StorageKeys.requireValid(key)).normalize();
    if (!p.startsWith(root)) {
      throw new IllegalArgumentException("Khóa file không hợp lệ: " + key);
    }
    return p;
  }
}
