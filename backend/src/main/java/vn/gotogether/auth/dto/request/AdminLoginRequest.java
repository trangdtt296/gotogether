package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.Size;

/**
 * Đăng nhập Web admin (ADM-01 AC-01). Ô trống được kiểm tra trong nghiệp vụ.
 *
 * @param email email quản trị, không phân biệt hoa thường, tối đa 100 ký tự (BR-02, QĐ-73)
 * @param password mật khẩu, tối đa 20 ký tự (BR-02, QĐ-70)
 */
public record AdminLoginRequest(@Size(max = 100) String email, @Size(max = 20) String password) {}
