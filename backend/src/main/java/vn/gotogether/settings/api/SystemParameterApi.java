package vn.gotogether.settings.api;

import java.time.Instant;
import java.util.Optional;

/**
 * Đọc tham số vận hành (giới hạn, thời gian, bán kính, điểm, bảo trì, phiên bản app) từ bảng {@code
 * system_parameter} (ADM-22, QĐ-47). Code nghiệp vụ không ghi cứng các con số này.
 *
 * <p>Thiếu dòng hoặc giá trị hỏng thì trả giá trị mặc định theo SRS trong {@link ParamKey}. Gọi sai
 * hàm đọc so với {@link ParamKey#type()} thì ném {@link IllegalArgumentException}.
 */
public interface SystemParameterApi {

  int getInt(ParamKey key);

  boolean getBoolean(ParamKey key);

  String getString(ParamKey key);

  /** Thời điểm ISO-8601 (vd {@code 2026-12-01T22:00:00+07:00}); ô trống nghĩa là chưa đặt. */
  Optional<Instant> getInstant(ParamKey key);

  /** Bỏ cache: lần đọc sau tải lại từ database. Gọi sau khi ADM-22 lưu tham số. */
  void evictCache();
}
