package vn.gotogether.cities.service;

import java.util.List;
import java.util.Optional;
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
  private final ProvinceCatalog provinces;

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

  @Override
  public Optional<CitySummary> find(long cityId) {
    return cities
        .findById(cityId)
        .filter(c -> !c.isDeleted())
        .map(c -> new CitySummary(c.getId(), c.getCode(), c.getName(), c.getShortName()));
  }

  @Override
  public boolean containsPoint(long cityId, double latitude, double longitude) {
    return cities
        .findById(cityId)
        .filter(c -> !c.isDeleted())
        .map(
            c ->
                c.getProvinceCode() == null
                    || provinces.contains(c.getProvinceCode(), latitude, longitude))
        .orElse(false);
  }

  @Override
  public Optional<Bounds> bounds(long cityId) {
    return cities
        .findById(cityId)
        .filter(c -> !c.isDeleted() && c.getProvinceCode() != null)
        .flatMap(c -> provinces.bounds(c.getProvinceCode()))
        .map(b -> new Bounds(b[0], b[1], b[2], b[3]));
  }
}
