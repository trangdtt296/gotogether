package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Quên mật khẩu: gửi mã đặt lại mật khẩu (APP-48 AC-02). Ô trống, sai định dạng được kiểm tra trong
 * nghiệp vụ để trả đúng MSG-48-01 / MSG-48-02.
 *
 * @param email email đã đăng ký (tối đa 100 ký tự sau khi bỏ khoảng trắng, QĐ-73)
 */
public record ForgotPasswordRequest(
    @Size(max = 150) String email, @NotNull @Valid LoginDeviceRequest device) {}
