package vn.gotogether.proposals.dto.response;

/**
 * Vùng bản đồ của thành phố đã chọn (APP-30 luồng chính bước 1). Tọa độ {@code null} khi thành phố
 * chưa gán ranh giới.
 *
 * @param centerLat trung tâm đô thị để mở bản đồ; {@code null} khi dịch vụ bản đồ không trả được
 */
public record AppPlaceArea(
    long cityId,
    String cityName,
    Double minLat,
    Double minLng,
    Double maxLat,
    Double maxLng,
    Double centerLat,
    Double centerLng) {}
