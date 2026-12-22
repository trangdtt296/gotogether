package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Kiểm tra mã OTP (APP-04 luồng chính bước 3, 4). Mã sai định dạng được coi như mã sai (V-02).
 *
 * @param email email đã nhận mã
 * @param flow luồng 1 (đăng ký) hoặc 2 (đặt lại mật khẩu); mã của luồng này không dùng cho luồng
 *     kia (BR-01)
 * @param code 6 chữ số người dùng nhập
 */
public record VerifyOtpRequest(
    @NotNull @Size(max = 150) String email,
    @NotNull OtpFlow flow,
    @NotNull @Size(max = 10) String code) {}
