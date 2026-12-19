package vn.gotogether.proposals.dto.response;

import java.util.List;

/** Kết quả tìm địa điểm trong thành phố (APP-30 bước 3, E4 khi rỗng). */
public record AppPlaceList(List<AppPlace> places) {

  /** Tọa độ {@code null} khi mới là gợi ý: gọi tiếp API chi tiết. */
  public record AppPlace(
      String id, String name, String address, Double latitude, Double longitude) {}
}
