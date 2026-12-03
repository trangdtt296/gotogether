package vn.gotogether.users.api;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

/**
 * Tài khoản người chơi cho module auth (đăng nhập APP-03). Các hàm tra cứu bỏ qua tài khoản đã xóa
 * vĩnh viễn ({@link AccountStatus#DELETED}, BR-15 của APP-03).
 */
public interface UserAccountApi {

  /**
   * Tra tài khoản theo ô "Tên đăng nhập hoặc Email" và khóa dòng để cập nhật bộ đếm sai mật khẩu.
   * Có ký tự @ thì tra theo email, không có thì theo tên đăng nhập (BR-02 của APP-03).
   *
   * @param identifier email đã chuẩn hóa (QĐ-44) hoặc tên đăng nhập chữ thường
   */
  Optional<LoginAccount> findForPasswordLogin(String identifier);

  Optional<LoginAccount> findByIdentity(IdentityProvider provider, String subject);

  Optional<LoginAccount> findByEmailNormalized(String emailNormalized);

  /** Ghi bộ đếm sai mật khẩu và thời điểm hết khóa tạm (BR-05 của APP-03). */
  void updatePasswordFailures(long userId, int failedCount, Instant lockedUntil);

  /** Đăng nhập thành công: ghi thời điểm hoạt động; {@code resetFailures} đưa bộ đếm về 0. */
  void markLoggedIn(long userId, Instant now, boolean resetFailures);

  /** Liên kết Google / Apple vào tài khoản đã có (BR-06 của APP-03). */
  void linkIdentity(long userId, IdentityProvider provider, String subject, String providerEmail);

  /** Tạo tài khoản mới qua Google / Apple kèm đồng ý điều khoản (A1, A9, A10, BR-07, BR-10). */
  LoginAccount createSocialAccount(NewSocialAccount account);

  /** Khôi phục tài khoản đang chờ xóa: hủy yêu cầu xóa (A8 của APP-03). */
  void cancelDeletion(long userId, Instant now);

  /** Thông tin tài khoản dùng khi đăng nhập. Không có dữ liệu hồ sơ. */
  record LoginAccount(
      long id,
      String username,
      String email,
      String passwordHash,
      AccountStatus status,
      int failedPasswordCount,
      Instant passwordLockedUntil,
      boolean profileCompleted,
      Instant deletionPurgeAfter) {}

  /**
   * Tài khoản mới tạo qua Google / Apple.
   *
   * @param consentDocumentIds phiên bản văn bản người dùng đã tích đồng ý (BR-10)
   */
  record NewSocialAccount(
      IdentityProvider provider,
      String subject,
      String email,
      String emailNormalized,
      String displayName,
      String avatarUrl,
      List<Long> consentDocumentIds,
      Instant consentedAt,
      String ipAddress) {}
}
