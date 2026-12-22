package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Đặt mật khẩu qua link trong email (ADM-01 A1 quên mật khẩu, A2 link mời).
 *
 * @param token mã trong link
 * @param newPassword mật khẩu mới theo BR-02, tối đa 20 ký tự
 */
public record AdminResetPasswordRequest(
    @NotBlank @Size(max = 200) String token, @NotBlank @Size(max = 20) String newPassword) {}
