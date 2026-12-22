package vn.gotogether.auth.dto.response;

import java.time.Instant;
import vn.gotogether.auth.domain.AdminAccount;
import vn.gotogether.auth.domain.AdminAccountStatus;
import vn.gotogether.shared.security.AdminRole;

/**
 * Một dòng của danh sách tài khoản quản trị (ADM-23 luồng chính bước 1).
 *
 * @param status INVITED (chưa đặt mật khẩu), ACTIVE, LOCKED (bị Quản trị khóa), DISABLED
 * @param lastLoginAt lần đăng nhập gần nhất; null nếu chưa đăng nhập
 */
public record AdminAccountResponse(
    long id,
    String email,
    String fullName,
    AdminRole role,
    AdminAccountStatus status,
    Instant lastLoginAt) {

  public static AdminAccountResponse of(AdminAccount a) {
    return new AdminAccountResponse(
        a.getId(), a.getEmail(), a.getFullName(), a.getRole(), a.getStatus(), a.getLastLoginAt());
  }
}
