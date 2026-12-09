package vn.gotogether.missions.dto.response;

import java.util.List;

/**
 * Kết quả tìm địa điểm (ADM-04).
 *
 * @param available false khi dịch vụ tìm kiếm tắt, lỗi hoặc hết hạn mức: form vẫn dùng được bằng
 *     cách bấm lên bản đồ
 */
public record PlaceSearchResponse(boolean available, List<PlaceResponse> items) {

  /** latitude, longitude null: gọi API chi tiết để lấy khi người dùng chọn. */
  public record PlaceResponse(
      String id,
      String name,
      String address,
      Double latitude,
      Double longitude,
      boolean approximate) {}
}
