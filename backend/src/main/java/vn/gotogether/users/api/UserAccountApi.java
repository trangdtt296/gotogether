package vn.gotogether.users.api;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.Set;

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

  /** Tài khoản đang đăng nhập, khóa dòng để cập nhật bộ đếm sai mật khẩu (APP-51 BR-04). */
  Optional<LoginAccount> lockById(long userId);

  /** Ghi bộ đếm sai mật khẩu và thời điểm hết khóa tạm (BR-05 của APP-03). */
  void updatePasswordFailures(long userId, int failedCount, Instant lockedUntil);

  /** Đăng nhập thành công: ghi thời điểm hoạt động; {@code resetFailures} đưa bộ đếm về 0. */
  void markLoggedIn(long userId, Instant now, boolean resetFailures);

  /** Liên kết Google / Apple vào tài khoản đã có (BR-06 của APP-03). */
  void linkIdentity(long userId, IdentityProvider provider, String subject, String providerEmail);

  /** Tạo tài khoản mới qua Google / Apple kèm đồng ý điều khoản (A1, A9, A10, BR-07, BR-10). */
  LoginAccount createSocialAccount(NewSocialAccount account);

  /**
   * Tên đăng nhập (đã đúng định dạng BR-02, chữ thường) còn trống không (V-03 của APP-52): đã có
   * người dùng, nằm trong danh sách dành riêng (ADM-22) hoặc còn trống.
   */
  UsernameAvailability checkUsername(String username);

  /** Gợi ý tối đa {@code count} tên còn trống, dựa trên tên người dùng vừa nhập (A1 của APP-52). */
  List<String> suggestUsernames(String username, int count);

  /**
   * Tạo tài khoản qua email ở APP-52: trạng thái "Đang hoạt động", kênh đăng ký "email" kèm đồng ý
   * điều khoản đã tích ở APP-49 (BR-07, QĐ-42).
   */
  LoginAccount createEmailAccount(NewEmailAccount account);

  /**
   * Đặt mật khẩu mới ở APP-50: thay mật khẩu đã băm, đưa bộ đếm sai mật khẩu về 0 và gỡ khóa tạm
   * (BR-05 của APP-50).
   *
   * @param passwordHash mật khẩu đã băm ở module auth
   */
  void resetPassword(long userId, String passwordHash);

  /** Tên hiển thị, thành phố chính và trạng thái tài khoản (APP-07). */
  Optional<UserProfile> findProfile(long userId);

  /** Id các phiên bản văn bản người dùng đã đồng ý (QĐ-45). */
  Set<Long> consentedDocumentIds(long userId);

  /** Đồng ý lại điều khoản mới ở bảng MSG-03-13 (APP-07 A8). */
  void recordReconsent(long userId, List<Long> documentIds, Instant now, String ipAddress);

  /** Khôi phục tài khoản đang chờ xóa: hủy yêu cầu xóa (A8 của APP-03). */
  void cancelDeletion(long userId, Instant now);

  /**
   * Chuyển tài khoản sang chờ xóa và ghi yêu cầu xóa (A3, BR-11 của APP-42; ADM-24).
   *
   * @param purgeAfter thời điểm xóa vĩnh viễn
   */
  void requestDeletion(long userId, DeletionSource source, Instant now, Instant purgeAfter);

  /** Nơi gửi yêu cầu xóa tài khoản. */
  enum DeletionSource {
    /** APP-42. */
    APP,
    /** Trang công khai ADM-24. */
    WEB
  }

  /** Liên kết của tài khoản với nhà cung cấp, rỗng khi chưa liên kết. */
  Optional<LinkedIdentity> findIdentity(long userId, IdentityProvider provider);

  /** Số liên kết Google / Apple của tài khoản (BR-02 của APP-42: giữ ít nhất 1 cách đăng nhập). */
  int countIdentities(long userId);

  /** Gỡ liên kết với nhà cung cấp (A4 của APP-42). Chưa liên kết thì không làm gì. */
  void unlinkIdentity(long userId, IdentityProvider provider);

  /** Liên kết Google / Apple của tài khoản. */
  record LinkedIdentity(long userId, IdentityProvider provider, String subject, String email) {}

  /** Thông tin tài khoản và hồ sơ dùng ở Trang chủ. */
  record UserProfile(
      String displayName, Long mainCityId, AccountStatus status, boolean profileCompleted) {}

  /** Kết quả kiểm tra tên đăng nhập (V-03 của APP-52). */
  enum UsernameAvailability {
    AVAILABLE,
    TAKEN,
    RESERVED
  }

  /**
   * Tài khoản mới tạo qua email (APP-52).
   *
   * @param passwordHash mật khẩu đã băm ở module auth (BR-08)
   * @param consentDocumentIds phiên bản văn bản đã tích ở APP-49 (BR-10 của APP-03)
   */
  record NewEmailAccount(
      String username,
      String email,
      String emailNormalized,
      String passwordHash,
      List<Long> consentDocumentIds,
      Instant consentedAt,
      String ipAddress) {}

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
