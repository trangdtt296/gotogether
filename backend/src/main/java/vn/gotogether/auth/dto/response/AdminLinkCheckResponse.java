package vn.gotogether.auth.dto.response;

import vn.gotogether.auth.service.admin.AdminPasswordService.LinkCheck;

/**
 * Kết quả kiểm tra link đặt mật khẩu khi mở trang.
 *
 * @param valid link còn dùng được
 * @param invite là link mời của ADM-23 (link hỏng thì nhờ Quản trị gửi lại lời mời)
 */
public record AdminLinkCheckResponse(boolean valid, boolean invite) {

  public static AdminLinkCheckResponse of(LinkCheck check) {
    return new AdminLinkCheckResponse(check.valid(), check.invite());
  }
}
