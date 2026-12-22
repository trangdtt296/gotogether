package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Đổi mật khẩu (APP-51 AC-04). Ô trống, sai quy tắc được kiểm tra trong nghiệp vụ để trả đúng
 * MSG-51-01 / MSG-51-02. Ô "Xác nhận mật khẩu mới" chỉ kiểm tra ở app (V-04).
 *
 * @param currentPassword mật khẩu hiện tại (không ghi log)
 * @param newPassword mật khẩu mới (không ghi log)
 */
public record ChangePasswordRequest(
    @Size(max = 100) String currentPassword,
    @Size(max = 100) String newPassword,
    @NotNull @Valid LoginDeviceRequest device) {}
