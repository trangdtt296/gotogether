package vn.gotogether.cities.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

/**
 * 34 tỉnh / thành sau sáp nhập kèm ranh giới, nạp sẵn từ {@code geo/vn-provinces.json} (sinh bằng
 * {@code node scripts/gen-provinces.mjs}). Admin chỉ chọn tỉnh, không vẽ vùng (ADM-18).
 */
@Component
class ProvinceCatalog {

  private static final String RESOURCE = "geo/vn-provinces.json";

  private final Map<String, Province> byCode = new LinkedHashMap<>();

  ProvinceCatalog(JsonMapper json) {
    try (InputStream in = new ClassPathResource(RESOURCE).getInputStream()) {
      json.readValue(in, ProvinceFile.class).provinces().forEach(p -> byCode.put(p.code(), p));
    } catch (IOException e) {
      throw new UncheckedIOException("Không đọc được " + RESOURCE, e);
    }
  }

  /** Theo thứ tự mã tỉnh. */
  List<Province> all() {
    return List.copyOf(byCode.values());
  }

  Optional<Province> find(String code) {
    return Optional.ofNullable(code).map(byCode::get);
  }

  /**
   * @param name tên đầy đủ, vd "Thành phố Hà Nội"
   * @param shortName tên không kèm "Tỉnh" / "Thành phố"
   * @param coordinates GeoJSON MultiPolygon: đa giác → vòng → [kinh độ, vĩ độ] (WGS84)
   */
  record Province(
      String code, String name, String shortName, List<List<List<List<Double>>>> coordinates) {}

  record ProvinceFile(String source, List<Province> provinces) {}
}
