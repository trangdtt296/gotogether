package vn.gotogether.users.api;

import java.time.Instant;
import java.time.LocalDate;
import java.util.Optional;

/**
 * Tra cứu và quản lý người dùng ở Web admin (ADM-16). Bỏ qua tài khoản đã xóa vĩnh viễn (BR-04).
 */
public interface UserAdminApi {

  Optional<UserRecord> find(long userId);

  /**
   * Khóa tài khoản đang hoạt động; đang là trưởng nhóm thì chuyển quyền (BR-01, APP-16 BR-08). Bên
   * gọi tự hủy phiên đăng nhập.
   */
  void lock(long userId);

  /** Mở khóa (A1). Quyền trưởng nhóm đã chuyển không lấy lại, trừ nhóm có trưởng nhóm bị khóa. */
  void unlock(long userId);

  /**
   * Sửa ngày sinh theo yêu cầu đã xác minh (A2, V-02).
   *
   * @return năm sinh cũ
   */
  int changeBirthDate(long userId, LocalDate birthDate);

  /**
   * @param purgeAfter ngày xóa vĩnh viễn, chỉ có khi đang chờ xóa
   */
  record UserRecord(
      long id,
      String username,
      String email,
      String displayName,
      String avatarUrl,
      boolean hasPassword,
      boolean google,
      boolean apple,
      Long mainCityId,
      LocalDate birthDate,
      String gender,
      Instant joinedAt,
      AccountStatus status,
      Instant purgeAfter) {}
}
