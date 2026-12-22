package vn.gotogether.users.dto.request;

import java.time.LocalDate;
import vn.gotogether.users.domain.Gender;

/**
 * Lưu hồ sơ ở lần đăng nhập đầu (APP-05 AC-08). Các ô để trống được phép ở đây: máy chủ tự kiểm tra
 * và trả đúng mã MSG cho từng ô (V-01 tới V-07, V-09, V-11).
 *
 * @param birthDate ngày sinh {@code yyyy-MM-dd}
 * @param mainCityId thành phố chính, một trong các thành phố đang hoạt động (BR-04)
 * @param avatarAction giữ ảnh hiện có (ảnh Google điền sẵn), xóa ảnh, hoặc dùng ảnh vừa tải lên
 * @param avatarKey khóa ảnh trả về từ {@code POST /app/me/avatar}, bắt buộc khi {@code SET}
 */
public record CompleteProfileRequest(
    String displayName,
    LocalDate birthDate,
    Gender gender,
    Long mainCityId,
    AvatarAction avatarAction,
    String avatarKey) {

  /** Cách xử lý ảnh đại diện khi lưu (luồng A1 của APP-05). */
  public enum AvatarAction {
    KEEP,
    REMOVE,
    SET
  }
}
