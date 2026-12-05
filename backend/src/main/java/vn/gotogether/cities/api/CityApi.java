package vn.gotogether.cities.api;

import java.util.List;

/** Danh mục thành phố (ADM-18) cho module khác. */
public interface CityApi {

  /** Thành phố đang hoạt động, theo thứ tự hiển thị (BR-04 của APP-05). */
  List<CitySummary> listActive();

  /** Thành phố có tồn tại và đang hoạt động không (BR-04, V-07 của APP-05). */
  boolean isActive(long cityId);

  /** Thông tin rút gọn của một thành phố. */
  record CitySummary(long id, String code, String name, String shortName) {}
}
