package vn.gotogether.users.dto.request;

import vn.gotogether.users.domain.Gender;
import vn.gotogether.users.dto.request.CompleteProfileRequest.AvatarAction;

/**
 * Sửa hồ sơ ở APP-41. Không có ngày sinh: ngày sinh khóa sau khi lưu ở APP-05 (QĐ-48, BR-04). Các
 * quy tắc và mã lỗi như APP-05 (V-01 tới V-03, V-07, V-09).
 *
 * @param mainCityId thành phố chính, một trong các thành phố đang hoạt động
 * @param avatarAction giữ ảnh hiện có, xóa ảnh, hoặc dùng ảnh vừa tải lên
 * @param avatarKey khóa ảnh trả về từ {@code POST /app/me/avatar}, bắt buộc khi {@code SET}
 */
public record UpdateProfileRequest(
    String displayName,
    Gender gender,
    Long mainCityId,
    AvatarAction avatarAction,
    String avatarKey) {}
