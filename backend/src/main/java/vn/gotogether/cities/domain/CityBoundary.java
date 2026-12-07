package vn.gotogether.cities.domain;

import java.util.ArrayList;
import java.util.List;
import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.Geometry;
import org.locationtech.jts.geom.GeometryFactory;
import org.locationtech.jts.geom.LinearRing;
import org.locationtech.jts.geom.Polygon;
import org.locationtech.jts.geom.PrecisionModel;

/**
 * Quy tắc thuần về vùng địa lý thành phố (ADM-18 V-01, BR-01). Vùng là GeoJSON {@code
 * MultiPolygon}: danh sách đa giác, mỗi đa giác là danh sách vòng (vòng đầu là biên ngoài, các vòng
 * sau là lỗ), mỗi vòng là danh sách điểm {@code [kinh độ, vĩ độ]}.
 */
public final class CityBoundary {

  private static final GeometryFactory FACTORY = new GeometryFactory(new PrecisionModel(), 4326);

  private CityBoundary() {}

  /**
   * Đổi tọa độ sang hình học; tự đóng vòng nếu điểm cuối khác điểm đầu.
   *
   * @return null khi tọa độ sai cấu trúc (thiếu điểm, ngoài phạm vi kinh / vĩ độ)
   */
  public static Geometry toGeometry(List<List<List<List<Double>>>> multiPolygon) {
    if (multiPolygon == null || multiPolygon.isEmpty()) {
      return null;
    }
    List<Polygon> polygons = new ArrayList<>();
    for (List<List<List<Double>>> rings : multiPolygon) {
      if (rings == null || rings.isEmpty()) {
        return null;
      }
      List<LinearRing> linearRings = new ArrayList<>();
      for (List<List<Double>> ring : rings) {
        LinearRing linearRing = toRing(ring);
        if (linearRing == null) {
          return null;
        }
        linearRings.add(linearRing);
      }
      polygons.add(
          FACTORY.createPolygon(
              linearRings.getFirst(),
              linearRings.subList(1, linearRings.size()).toArray(LinearRing[]::new)));
    }
    return FACTORY.createMultiPolygon(polygons.toArray(Polygon[]::new));
  }

  /** V-01: đa giác không tự cắt, các đa giác con không chồng nhau, có diện tích. */
  public static boolean isValid(Geometry geometry) {
    return geometry != null && !geometry.isEmpty() && geometry.isValid() && geometry.getArea() > 0;
  }

  /** BR-01: hai vùng có phần trong chung (chỉ chạm cạnh / chạm đỉnh thì không tính là chồng). */
  public static boolean overlaps(Geometry a, Geometry b) {
    return a.getEnvelopeInternal().intersects(b.getEnvelopeInternal()) && a.relate(b, "T********");
  }

  /**
   * Tọa độ để lưu: mỗi vòng khép kín (điểm cuối trùng điểm đầu như chuẩn GeoJSON), chỉ giữ kinh độ,
   * vĩ độ làm tròn 7 chữ số thập phân (~1 cm). Gọi sau khi {@link #toGeometry} hợp lệ.
   */
  public static List<List<List<List<Double>>>> normalize(
      List<List<List<List<Double>>>> multiPolygon) {
    return multiPolygon.stream()
        .map(
            polygon ->
                polygon.stream()
                    .map(
                        ring -> {
                          List<List<Double>> out = new ArrayList<>(ring.size() + 1);
                          ring.forEach(p -> out.add(List.of(round(p.get(0)), round(p.get(1)))));
                          if (!out.getFirst().equals(out.getLast())) {
                            out.add(out.getFirst());
                          }
                          return List.copyOf(out);
                        })
                    .toList())
        .toList();
  }

  private static double round(double value) {
    return Math.round(value * 1e7) / 1e7;
  }

  /** Số đỉnh hiển thị trên màn hình (không tính điểm đóng vòng). */
  public static int pointCount(List<List<List<List<Double>>>> multiPolygon) {
    if (multiPolygon == null) {
      return 0;
    }
    return multiPolygon.stream()
        .flatMap(List::stream)
        .mapToInt(ring -> Math.max(0, ring.size() - 1))
        .sum();
  }

  private static LinearRing toRing(List<List<Double>> ring) {
    if (ring == null || ring.size() < 3) {
      return null;
    }
    List<Coordinate> coordinates = new ArrayList<>(ring.size() + 1);
    for (List<Double> position : ring) {
      if (position == null || position.size() < 2) {
        return null;
      }
      Double lng = position.get(0);
      Double lat = position.get(1);
      if (lng == null || lat == null || Math.abs(lng) > 180 || Math.abs(lat) > 90) {
        return null;
      }
      coordinates.add(new Coordinate(lng, lat));
    }
    if (!coordinates.getFirst().equals2D(coordinates.getLast())) {
      coordinates.add(new Coordinate(coordinates.getFirst()));
    }
    if (coordinates.size() < 4) {
      return null;
    }
    return FACTORY.createLinearRing(coordinates.toArray(Coordinate[]::new));
  }
}
