package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Hoàn tất đăng ký (APP-52 AC-05, luồng chính bước 6). Xác nhận mật khẩu (V-05) chỉ kiểm tra ở app.
 *
 * @param verificationToken mã phiên đăng ký nhận ở APP-04 (BR-12)
 * @param username tên đăng nhập (BR-02)
 * @param password mật khẩu gốc, chỉ đi qua HTTPS và được băm ngay ở máy chủ (BR-08)
 * @param device thiết bị, lưu kèm phiên đăng nhập
 */
public record CompleteRegisterRequest(
    @NotBlank @Size(max = 200) String verificationToken,
    @Size(max = 40) String username,
    @Size(max = 100) String password,
    @NotNull @Valid LoginDeviceRequest device) {}
