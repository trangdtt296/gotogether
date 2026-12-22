package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Hủy phiên đặt lại mật khẩu khi người dùng chọn "Hủy" ở MSG-50-06 (A1 của APP-50).
 *
 * @param resetToken mã phiên đặt lại nhận ở APP-04 luồng 2
 */
public record CancelResetPasswordRequest(@NotBlank @Size(max = 200) String resetToken) {}
