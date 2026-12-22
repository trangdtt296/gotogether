package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Đổi mật khẩu của tôi (ADM-01 A3); mật khẩu tối đa 20 ký tự (BR-02). */
public record AdminChangePasswordRequest(
    @NotBlank @Size(max = 20) String currentPassword,
    @NotBlank @Size(max = 20) String newPassword) {}
