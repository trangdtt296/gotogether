package vn.gotogether.shared.places;

import java.util.List;
import java.util.Optional;

/** Tìm địa điểm theo tên / địa chỉ (geocoding). Chỉ chữ người dùng gõ được gửi ra ngoài. */
public interface PlaceSearch {

  /**
   * @param bias khung ưu tiên kết quả (vùng thành phố); null = cả nước
   * @throws PlaceSearchException khi nhà cung cấp lỗi hoặc hết hạn mức
   */
  List<Place> search(String query, Bias bias);

  /** Tọa độ của một kết quả chưa có tọa độ (Goong chỉ trả mã khi gợi ý). */
  Optional<Place> detail(String placeId);

  /**
   * Địa chỉ của một điểm trên bản đồ (APP-30); rỗng khi nhà cung cấp không có địa chỉ ở đó.
   *
   * @throws PlaceSearchException khi nhà cung cấp lỗi hoặc hết hạn mức
   */
  Optional<Place> reverse(double latitude, double longitude);

  /** Vùng ưu tiên: hình chữ nhật bao ranh giới thành phố. */
  record Bias(double minLat, double minLng, double maxLat, double maxLng) {
    public double centerLat() {
      return (minLat + maxLat) / 2;
    }

    public double centerLng() {
      return (minLng + maxLng) / 2;
    }
  }

  /**
   * latitude, longitude có thể null khi chỉ là gợi ý (xem {@link #detail}). approximate: kết quả là
   * đường / khu vực / hồ…, tọa độ chỉ gần đúng, chưa chắc đúng cửa quán.
   */
  record Place(
      String id,
      String name,
      String address,
      Double latitude,
      Double longitude,
      boolean approximate) {
    public Place(String id, String name, String address, Double latitude, Double longitude) {
      this(id, name, address, latitude, longitude, false);
    }
  }

  class PlaceSearchException extends RuntimeException {
    public PlaceSearchException(String message, Throwable cause) {
      super(message, cause);
    }
  }
}
