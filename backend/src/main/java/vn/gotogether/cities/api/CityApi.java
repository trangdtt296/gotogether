package vn.gotogether.cities.api;

import java.util.List;
import java.util.Optional;

/** Danh mục thành phố (ADM-18) cho module khác. */
public interface CityApi {

  /** Mọi thành phố, theo thứ tự hiển thị (BR-04 của APP-05). */
  List<CitySummary> list();

  /** Thành phố có tồn tại không (BR-04, V-07 của APP-05). */
  boolean exists(long cityId);

  /** Một thành phố theo id. */
  Optional<CitySummary> find(long cityId);

  /**
   * Điểm (WGS84) có nằm trong vùng địa lý của thành phố không (ranh giới tỉnh, APP-17 BR-02). Thành
   * phố chưa gán tỉnh thì không kiểm tra được và trả {@code true}.
   */
  boolean containsPoint(long cityId, double latitude, double longitude);

  /** Hình chữ nhật bao ranh giới thành phố (phần đất lớn nhất); rỗng khi chưa gán tỉnh. */
  Optional<Bounds> bounds(long cityId);

  record Bounds(double minLat, double minLng, double maxLat, double maxLng) {}

  /** Thông tin rút gọn của một thành phố. */
  record CitySummary(long id, String code, String name, String shortName) {}
}
