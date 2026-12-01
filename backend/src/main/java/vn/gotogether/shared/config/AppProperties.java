package vn.gotogether.shared.config;

import java.time.Duration;
import java.time.ZoneId;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Cấu hình riêng của ứng dụng (tiền tố {@code app.*}), khác nhau theo môi trường dev / prod.
 *
 * @param env tên môi trường đang chạy: dev | prod | test
 * @param version phiên bản backend
 * @param timeZone múi giờ máy chủ dùng để tính tuần chơi (QĐ-50)
 */
@ConfigurationProperties(prefix = "app")
public record AppProperties(
    String env, String version, ZoneId timeZone, Jwt jwt, Storage storage, Mail mail, Cors cors) {

  /** Khóa ký JWT (HS256, tối thiểu 32 byte) và thời hạn token. */
  public record Jwt(String secret, Duration accessTtl, Duration refreshTtl) {}

  /** Nơi lưu ảnh: {@code local} (dev) hoặc {@code s3} (prod). */
  public record Storage(String mode, String localDir) {}

  /** Cách gửi email: {@code log} (dev – chỉ ghi log) hoặc {@code smtp} (prod). */
  public record Mail(String mode, String from) {}

  /** Các origin web được gọi API. */
  public record Cors(List<String> allowedOrigins) {}
}
