package vn.gotogether.shared.storage;

import java.io.InputStream;
import java.net.URI;
import java.util.Optional;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.DisposableBean;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.DefaultCredentialsProvider;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.S3ClientBuilder;
import vn.gotogether.shared.config.AppProperties;

/**
 * Lưu file vào kho S3-compatible (prod, KAN-16): AWS S3, Cloudflare R2, MinIO… Bucket để riêng tư;
 * file công khai đọc qua CDN ({@code app.storage.public-base-url}) đặt trước bucket.
 *
 * <p>Khóa truy cập lấy từ biến môi trường {@code S3_ACCESS_KEY} / {@code S3_SECRET_KEY}; để trống
 * thì dùng chuỗi credentials mặc định của AWS (vd IAM role của server).
 */
@Slf4j
@Component
@ConditionalOnProperty(name = "app.storage.mode", havingValue = "s3")
public class S3FileStorage implements FileStorage, DisposableBean {

  private final AppProperties.Storage props;
  private final String bucket;
  private final S3Client s3;

  public S3FileStorage(AppProperties props) {
    this.props = props.storage();
    AppProperties.Storage.S3 cfg = this.props.s3();
    if (cfg == null || !StringUtils.hasText(cfg.bucket())) {
      throw new IllegalStateException("Thiếu cấu hình app.storage.s3.bucket (S3_BUCKET)");
    }
    this.bucket = cfg.bucket();
    this.s3 = buildClient(cfg);
    log.info("Kho ảnh S3: bucket={}, endpoint={}", bucket, cfg.endpoint());
  }

  private static S3Client buildClient(AppProperties.Storage.S3 cfg) {
    S3ClientBuilder builder =
        S3Client.builder()
            .region(Region.of(StringUtils.hasText(cfg.region()) ? cfg.region() : "auto"))
            .forcePathStyle(cfg.pathStyle());
    if (StringUtils.hasText(cfg.endpoint())) {
      builder.endpointOverride(URI.create(cfg.endpoint()));
    }
    if (StringUtils.hasText(cfg.accessKey()) && StringUtils.hasText(cfg.secretKey())) {
      builder.credentialsProvider(
          StaticCredentialsProvider.create(
              AwsBasicCredentials.create(cfg.accessKey(), cfg.secretKey())));
    } else {
      builder.credentialsProvider(DefaultCredentialsProvider.builder().build());
    }
    return builder.build();
  }

  @Override
  public String save(String key, InputStream content, long size, String contentType) {
    StorageKeys.requireWithinLimit(size, props.maxObjectSize());
    s3.putObject(
        b -> b.bucket(bucket).key(StorageKeys.requireValid(key)).contentType(contentType),
        RequestBody.fromInputStream(content, size));
    return key;
  }

  @Override
  public InputStream read(String key) {
    return s3.getObject(b -> b.bucket(bucket).key(StorageKeys.requireValid(key)));
  }

  @Override
  public void delete(String key) {
    s3.deleteObject(b -> b.bucket(bucket).key(StorageKeys.requireValid(key)));
  }

  @Override
  public Optional<String> publicUrl(String key) {
    return StorageKeys.publicUrl(props.publicBaseUrl(), key);
  }

  @Override
  public void destroy() {
    s3.close();
  }
}
