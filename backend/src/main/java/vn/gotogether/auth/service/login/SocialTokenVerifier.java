package vn.gotogether.auth.service.login;

import vn.gotogether.users.api.IdentityProvider;

/**
 * Xác thực ID token Google / Apple app gửi lên và lấy thông tin tài khoản (A1, A9 của APP-03). Biên
 * tích hợp với Google / Apple.
 */
public interface SocialTokenVerifier {

  /**
   * @return thông tin tài khoản nhà cung cấp
   * @throws vn.gotogether.shared.error.BusinessException MSG-03-07 nếu token không hợp lệ (V-09)
   */
  SocialProfile verify(IdentityProvider provider, String idToken);

  /**
   * Thông tin nhà cung cấp trả về.
   *
   * @param subject mã định danh cố định của tài khoản Google / Apple ID
   * @param emailVerified nhà cung cấp đã xác thực email (chỉ tự liên kết khi đã xác thực, BR-06)
   */
  record SocialProfile(
      String subject, String email, boolean emailVerified, String name, String avatarUrl) {}
}
