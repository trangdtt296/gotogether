package vn.gotogether.missions.api;

import java.util.List;
import java.util.Optional;

/**
 * Danh sách hình tem do ADM-20 quản lý, để ADM-04 chọn và APP-20 hiện. Module stamps cài đặt; khai
 * báo ở đây để missions không phụ thuộc ngược stamps.
 */
public interface StampIconApi {

  /** Các hình đang bật, theo thứ tự ở ADM-20. */
  List<StampIconOption> enabled();

  /** Cả hình đã tắt, vì nhiệm vụ đã chọn vẫn giữ hình (ADM-20 BR-07). */
  Optional<StampIconOption> find(long id);

  record StampIconOption(long id, String key, String name, String imageUrl, boolean enabled) {
    public StampIcon icon() {
      return new StampIcon(key, imageUrl);
    }
  }
}
