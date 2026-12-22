package vn.gotogether.shared.storage;

import java.util.Optional;
import java.util.regex.Pattern;
import org.springframework.util.unit.DataSize;

/** Kiểm tra dùng chung cho mọi kho: khóa file hợp lệ, dung lượng, địa chỉ CDN. */
final class StorageKeys {

  /** Chữ thường, số, '-', '_', '.', '/'; không bắt đầu bằng '/' và không chứa "..". */
  private static final Pattern KEY = Pattern.compile("[a-z0-9][a-z0-9._/-]{0,511}");

  private StorageKeys() {}

  static String requireValid(String key) {
    if (key == null || !KEY.matcher(key).matches() || key.contains("..")) {
      throw new IllegalArgumentException("Khóa file không hợp lệ: " + key);
    }
    return key;
  }

  static void requireWithinLimit(long size, DataSize max) {
    if (max != null && size > max.toBytes()) {
      throw new FileTooLargeException(size, max.toBytes());
    }
  }

  static Optional<String> publicUrl(String baseUrl, String key) {
    if (baseUrl == null || baseUrl.isBlank()) {
      return Optional.empty();
    }
    String base = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length() - 1) : baseUrl;
    return Optional.of(base + "/" + requireValid(key));
  }
}
