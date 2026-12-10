package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import vn.gotogether.shared.security.AdminRole;

/**
 * Thêm tài khoản quản trị và gửi lời mời (ADM-23 AC-01).
 *
 * @param email email đăng nhập, tối đa 100 ký tự (QĐ-43, QĐ-73)
 * @param fullName tên hiển thị
 * @param role MVP chỉ nhận Quản trị, Nội dung, Kiểm duyệt (quyết định 10/12/2026)
 */
public record InviteAdminRequest(
    @NotBlank @Size(max = 100) String email,
    @NotBlank @Size(max = 100) String fullName,
    @NotNull AdminRole role) {}
