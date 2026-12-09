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

  /** Điểm (vĩ độ, kinh độ) có nằm trong ranh giới tỉnh không; lỗ trống của đa giác được loại. */
  boolean contains(String code, double latitude, double longitude) {
    return find(code)
        .map(
            p ->
                p.coordinates().stream()
                    .anyMatch(
                        polygon -> {
                          if (polygon.isEmpty() || !inRing(polygon.get(0), latitude, longitude)) {
                            return false;
                          }
                          return polygon.stream()
                              .skip(1)
                              .noneMatch(hole -> inRing(hole, latitude, longitude));
                        }))
        .orElse(false);
  }

  /**
   * Hình chữ nhật bao đa giác lớn nhất (bỏ qua đảo xa) dưới dạng {minLat, minLng, maxLat, maxLng}.
   */
  Optional<double[]> bounds(String code) {
    return find(code)
        .flatMap(
            p ->
                p.coordinates().stream()
                    .filter(polygon -> !polygon.isEmpty())
                    .max(java.util.Comparator.comparingInt(polygon -> polygon.get(0).size())))
        .map(
            polygon -> {
              double minLat = 90, minLng = 180, maxLat = -90, maxLng = -180;
              for (List<Double> pt : polygon.get(0)) {
                minLng = Math.min(minLng, pt.get(0));
                maxLng = Math.max(maxLng, pt.get(0));
                minLat = Math.min(minLat, pt.get(1));
                maxLat = Math.max(maxLat, pt.get(1));
              }
              return new double[] {minLat, minLng, maxLat, maxLng};
            });
  }

  /** Ray casting trên vòng [kinh độ, vĩ độ]. */
  private static boolean inRing(List<List<Double>> ring, double lat, double lng) {
    boolean inside = false;
    for (int i = 0, j = ring.size() - 1; i < ring.size(); j = i++) {
      double xi = ring.get(i).get(0);
      double yi = ring.get(i).get(1);
      double xj = ring.get(j).get(0);
      double yj = ring.get(j).get(1);
      if ((yi > lat) != (yj > lat) && lng < (xj - xi) * (lat - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
    return inside;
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
