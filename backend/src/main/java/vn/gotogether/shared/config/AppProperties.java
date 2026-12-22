package vn.gotogether.shared.config;

import java.time.Duration;
import java.time.ZoneId;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.util.unit.DataSize;

/**
 * Cấu hình riêng của ứng dụng (tiền tố {@code app.*}), khác nhau theo môi trường dev / prod.
 *
 * @param env tên môi trường đang chạy: dev | prod | test
 * @param version phiên bản backend
 * @param timeZone múi giờ máy chủ dùng để tính tuần chơi (QĐ-50)
 */
@ConfigurationProperties(prefix = "app")
public record AppProperties(
    String env,
    String version,
    ZoneId timeZone,
    Jwt jwt,
    Storage storage,
    Mail mail,
    Push push,
    Cors cors,
    AdminSession adminSession,
    AdminAuth adminAuth) {

  /** Khóa ký JWT (HS256, tối thiểu 32 byte) và thời hạn token. */
  public record Jwt(String secret, Duration accessTtl, Duration refreshTtl) {}

  /**
   * Nơi lưu ảnh (KAN-16): {@code local} (dev) hoặc {@code s3} (prod, kho S3-compatible).
   *
   * @param localDir thư mục lưu ở dev
   * @param publicBaseUrl địa chỉ CDN (hoặc bucket công khai) đứng trước kho ảnh, vd {@code
   *     https://cdn.gotogether.vn}; trống = chưa có CDN
   * @param maxObjectSize dung lượng tối đa một file; giới hạn kỹ thuật chung, giới hạn nghiệp vụ
   *     của từng màn hình kiểm tra riêng
   */
  public record Storage(
      String mode, String localDir, String publicBaseUrl, DataSize maxObjectSize, S3 s3) {

    /**
     * Kho S3-compatible (AWS S3, Cloudflare R2, MinIO…).
     *
     * @param endpoint trống = AWS S3 theo {@code region}; có giá trị = nhà cung cấp S3-compatible
     * @param pathStyle bật khi nhà cung cấp không hỗ trợ tên bucket trong tên miền (MinIO)
     */
    public record S3(
        String endpoint,
        String region,
        String bucket,
        String accessKey,
        String secretKey,
        boolean pathStyle) {}
  }

  /**
   * Cách gửi email: {@code log} (dev – chỉ ghi log), {@code smtp}, hoặc {@code brevo} (API HTTPS
   * của Brevo, cho máy chủ chặn cổng SMTP như Render Free).
   */
  public record Mail(String mode, String from, Brevo brevo) {}

  /** API gửi email của Brevo; khóa chỉ đặt bằng biến môi trường {@code BREVO_API_KEY}. */
  public record Brevo(String apiKey, String baseUrl) {}

  /**
   * Push notification (KAN-16): {@code log} (dev – chỉ ghi log) hoặc {@code fcm} (Firebase Cloud
   * Messaging; iOS đi qua APNs bằng khóa APNs đã tải lên Firebase).
   *
   * @param credentialsJson nội dung khóa service account Firebase, dạng JSON thô hoặc base64 (dùng
   *     cho server / GitHub Secrets); ưu tiên hơn {@code credentialsPath}
   * @param credentialsPath đường dẫn file khóa service account Firebase (dùng ở máy dev)
   */
  public record Push(String mode, String credentialsJson, String credentialsPath) {}

  /**
   * Phiên Web admin (ADM-01 BR-05). Cấu hình ở đây vì ADM-22 chưa có tham số (docs/ba-notes.md).
   *
   * @param absoluteTimeout hết hạn sau khoảng này tính từ lúc đăng nhập (8 giờ)
   * @param idleTimeout hết hạn khi không thao tác quá khoảng này (30 phút)
   */
  public record AdminSession(Duration absoluteTimeout, Duration idleTimeout) {}

  /**
   * Đăng nhập Web admin (ADM-01).
   *
   * @param webBaseUrl địa chỉ Web admin, dùng tạo link đặt lại mật khẩu trong email (A1)
   * @param totpEncryptionKey khóa AES-256 (base64, 32 byte) mã hóa khóa xác thực 2 bước lưu trong
   *     DB (BR-04)
   * @param totpIssuer tên hiện trong ứng dụng xác thực
   * @param twoFactorEnabled bật xác thực 2 bước (BR-04); MVP tắt (quyết định ngày 04/12/2026)
   */
  public record AdminAuth(
      String webBaseUrl, String totpEncryptionKey, String totpIssuer, boolean twoFactorEnabled) {}

  /** Các origin web được gọi API. */
  public record Cors(List<String> allowedOrigins) {}
}
