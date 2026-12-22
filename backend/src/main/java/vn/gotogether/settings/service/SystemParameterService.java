package vn.gotogether.settings.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.format.DateTimeParseException;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.ParamValueType;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.settings.domain.SystemParameter;
import vn.gotogether.settings.repository.SystemParameterRepository;

/**
 * Cài đặt {@link SystemParameterApi}: một chỗ đọc mọi tham số vận hành (giới hạn, thời gian, bán
 * kính, điểm, bảo trì, phiên bản app) từ bảng {@code system_parameter} (ADM-22, QĐ-47). Code nghiệp
 * vụ không ghi cứng các con số này.
 *
 * <ul>
 *   <li>Cache toàn bộ bảng trong bộ nhớ, tự tải lại sau {@code app.settings.cache-ttl} (mặc định 30
 *       giây). ADM-22 lưu xong gọi {@link #evictCache()} để giá trị mới có hiệu lực ngay.
 *   <li>Bảng thiếu dòng hoặc giá trị hỏng: dùng giá trị mặc định theo SRS trong {@link ParamKey} và
 *       ghi log cảnh báo, không làm hỏng request của người dùng.
 * </ul>
 */
@Slf4j
@Service
class SystemParameterService implements SystemParameterApi {

  private final SystemParameterRepository repository;
  private final Clock clock;
  private final Duration cacheTtl;

  private volatile Snapshot snapshot;

  SystemParameterService(
      SystemParameterRepository repository,
      Clock clock,
      @Value("${app.settings.cache-ttl:PT30S}") Duration cacheTtl) {
    this.repository = repository;
    this.clock = clock;
    this.cacheTtl = cacheTtl;
  }

  @Override
  public int getInt(ParamKey key) {
    String raw = raw(key, ParamValueType.INT);
    try {
      return Integer.parseInt(raw.strip());
    } catch (NumberFormatException e) {
      return Integer.parseInt(fallback(key, raw));
    }
  }

  @Override
  public boolean getBoolean(ParamKey key) {
    String raw = raw(key, ParamValueType.BOOLEAN).strip();
    if (!raw.equalsIgnoreCase("true") && !raw.equalsIgnoreCase("false")) {
      raw = fallback(key, raw);
    }
    return Boolean.parseBoolean(raw);
  }

  @Override
  public String getString(ParamKey key) {
    return raw(key, ParamValueType.STRING);
  }

  /** Thời điểm ISO-8601 (vd {@code 2026-12-01T22:00:00+07:00}); ô trống nghĩa là chưa đặt. */
  @Override
  public Optional<Instant> getInstant(ParamKey key) {
    String raw = raw(key, ParamValueType.TIMESTAMP).strip();
    if (raw.isEmpty()) {
      return Optional.empty();
    }
    try {
      return Optional.of(OffsetDateTime.parse(raw).toInstant());
    } catch (DateTimeParseException e) {
      String def = fallback(key, raw);
      return def.isBlank() ? Optional.empty() : Optional.of(OffsetDateTime.parse(def).toInstant());
    }
  }

  /** Bỏ cache: lần đọc sau tải lại từ database. Gọi sau khi ADM-22 lưu tham số. */
  @Override
  public void evictCache() {
    snapshot = null;
  }

  private String raw(ParamKey key, ParamValueType expected) {
    if (key.type() != expected) {
      // Lỗi lập trình: gọi sai hàm đọc cho kiểu tham số
      throw new IllegalArgumentException(
          "Tham số " + key.key() + " có kiểu " + key.type() + ", không đọc bằng kiểu " + expected);
    }
    String value = current().values().get(key.key());
    if (value == null) {
      log.warn("Thiếu tham số hệ thống {} trong database, dùng mặc định SRS", key.key());
      return key.defaultValue();
    }
    return value;
  }

  private String fallback(ParamKey key, String badValue) {
    log.warn(
        "Tham số hệ thống {} có giá trị không hợp lệ '{}', dùng mặc định SRS", key.key(), badValue);
    return key.defaultValue();
  }

  private Snapshot current() {
    Snapshot s = snapshot;
    Instant now = clock.instant();
    if (s == null || !now.isBefore(s.loadedAt().plus(cacheTtl))) {
      synchronized (this) {
        s = snapshot;
        if (s == null || !now.isBefore(s.loadedAt().plus(cacheTtl))) {
          s = load(now);
          snapshot = s;
        }
      }
    }
    return s;
  }

  private Snapshot load(Instant now) {
    Map<String, String> values =
        repository.findAll().stream()
            .collect(
                Collectors.toUnmodifiableMap(
                    SystemParameter::getParamKey, SystemParameter::getParamValue));
    return new Snapshot(values, now);
  }

  private record Snapshot(Map<String, String> values, Instant loadedAt) {}
}
