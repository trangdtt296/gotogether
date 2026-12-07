package vn.gotogether.cities.dto.response;

import java.time.Instant;
import java.util.List;
import vn.gotogether.cities.domain.CityStatus;

/**
 * Chi tiết thành phố ADM-18, kèm vùng địa lý.
 *
 * @param boundary tọa độ GeoJSON MultiPolygon; null khi chưa có vùng
 * @param pointCount số đỉnh của vùng
 */
public record AdminCityDetailResponse(
    long id,
    String code,
    String name,
    String shortName,
    int sortOrder,
    CityStatus status,
    List<List<List<List<Double>>>> boundary,
    int pointCount,
    Instant updatedAt) {}
