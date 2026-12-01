package vn.gotogether.shared.storage;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;
import vn.gotogether.shared.config.AppProperties;

/** Lưu file vào thư mục local (app.storage.local-dir) – dùng cho dev. */
@Component
@ConditionalOnProperty(name = "app.storage.mode", havingValue = "local", matchIfMissing = true)
public class LocalFileStorage implements FileStorage {

  private final Path root;

  public LocalFileStorage(AppProperties props) {
    this.root = Path.of(props.storage().localDir()).toAbsolutePath().normalize();
  }

  @Override
  public String save(String key, InputStream content) {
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

  private Path resolve(String key) {
    Path p = root.resolve(key).normalize();
    if (!p.startsWith(root)) {
      throw new IllegalArgumentException("Khóa file không hợp lệ: " + key);
    }
    return p;
  }
}
