package vn.gotogether.cities.service;

import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.repository.CityRepository;

/** Cài đặt {@link CityApi}: đọc danh mục thành phố do admin quản lý ở ADM-18. */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
class CityService implements CityApi {

  private final CityRepository cities;

  @Override
  public List<CitySummary> list() {
    return cities.findByDeletedFalseOrderBySortOrderAscIdAsc().stream()
        .map(c -> new CitySummary(c.getId(), c.getCode(), c.getName(), c.getShortName()))
        .toList();
  }

  @Override
  public boolean exists(long cityId) {
    return cities.existsByIdAndDeletedFalse(cityId);
  }
}
