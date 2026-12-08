package vn.gotogether.cities.api;

import java.util.List;

/** Danh mục thành phố (ADM-18) cho module khác. */
public interface CityApi {

  /** Mọi thành phố, theo thứ tự hiển thị (BR-04 của APP-05). */
  List<CitySummary> list();

  /** Thành phố có tồn tại không (BR-04, V-07 của APP-05). */
  boolean exists(long cityId);

  /** Thông tin rút gọn của một thành phố. */
  record CitySummary(long id, String code, String name, String shortName) {}
}
