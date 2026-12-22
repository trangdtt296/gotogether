package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Hủy phiên đăng ký khi người dùng chọn "Thoát" ở APP-52 (A2).
 *
 * @param verificationToken mã phiên đăng ký nhận ở APP-04
 */
public record CancelRegisterRequest(@NotBlank @Size(max = 200) String verificationToken) {}
