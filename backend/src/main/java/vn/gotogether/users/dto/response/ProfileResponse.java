package vn.gotogether.users.dto.response;

import java.time.LocalDate;
import vn.gotogether.users.domain.Gender;

/**
 * Hồ sơ của người đang đăng nhập (APP-05). Trước khi hoàn tất chỉ có tên, ảnh điền sẵn từ Google
 * (BR-06); các ô còn lại trống.
 *
 * @param avatarUrl địa chỉ xem được của ảnh đại diện (ảnh Google, hoặc ảnh đã tải lên khi kho ảnh
 *     có CDN); {@code null} khi chưa có ảnh hoặc chưa xem được
 * @param hasAvatar có ảnh đại diện (kể cả khi chưa có địa chỉ xem được)
 * @param signupMethod cách đăng ký, dùng cho sự kiện đo lường {@code profile_view}
 */
public record ProfileResponse(
    String displayName,
    String avatarUrl,
    boolean hasAvatar,
    LocalDate birthDate,
    Gender gender,
    Long mainCityId,
    SignupMethod signupMethod,
    boolean profileCompleted) {

  /** Cách đăng ký tài khoản (mục 12 của APP-05). */
  public enum SignupMethod {
    EMAIL_PASSWORD,
    GOOGLE,
    APPLE
  }
}
