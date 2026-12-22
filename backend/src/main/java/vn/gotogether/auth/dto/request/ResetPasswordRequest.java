package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Đặt mật khẩu mới (APP-50 AC-03). Ô trống, sai quy tắc được kiểm tra trong nghiệp vụ để trả đúng
 * MSG-50-01 / MSG-50-02. Ô "Xác nhận mật khẩu mới" chỉ kiểm tra ở app (V-03).
 *
 * @param resetToken mã phiên đặt lại nhận ở APP-04 luồng 2
 * @param password mật khẩu mới (không ghi log)
 */
public record ResetPasswordRequest(
    @NotBlank @Size(max = 200) String resetToken,
    @Size(max = 100) String password,
    @NotNull @Valid LoginDeviceRequest device) {}
