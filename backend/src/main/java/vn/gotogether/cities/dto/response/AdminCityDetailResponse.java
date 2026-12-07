package vn.gotogether.cities.dto.response;

import java.time.Instant;
import java.util.List;
import vn.gotogether.cities.domain.CityStatus;

/**
 * Chi tiết thành phố ADM-18, kèm vùng địa lý.
 *
 * @param boundary ranh giới tỉnh, GeoJSON MultiPolygon; null khi chưa gán tỉnh
 */
public record AdminCityDetailResponse(
    long id,
    String code,
    String name,
    String shortName,
    int sortOrder,
    CityStatus status,
    String provinceCode,
    String provinceName,
    List<List<List<List<Double>>>> boundary,
    Instant updatedAt) {}
