package vn.gotogether.cities.dto.request;

import jakarta.validation.constraints.NotNull;
import java.util.List;

/**
 * Lưu vùng địa lý (ADM-18 AC-01). Web đổi đa giác vẽ trên bản đồ hoặc tệp GeoJSON (Polygon /
 * MultiPolygon / Feature / FeatureCollection) về tọa độ {@code MultiPolygon}.
 *
 * @param coordinates tọa độ GeoJSON MultiPolygon: đa giác → vòng → điểm {@code [kinh độ, vĩ độ]}
 */
public record SaveCityBoundaryRequest(@NotNull List<List<List<List<Double>>>> coordinates) {}
