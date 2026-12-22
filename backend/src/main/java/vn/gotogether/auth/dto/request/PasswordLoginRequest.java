package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Đăng nhập bằng mật khẩu (APP-03 AC-04). Ô trống được kiểm tra trong nghiệp vụ để trả đúng
 * MSG-03-01 / MSG-03-02.
 *
 * @param identifier tên đăng nhập hoặc email (tối đa 100 ký tự, QĐ-73)
 * @param password mật khẩu, giữ nguyên từng ký tự (BR-03)
 * @param restoreAccount người dùng bấm "Khôi phục tài khoản" ở MSG-03-12 (AC-13)
 * @param attestationToken mã App Attest / Play Integrity; trống khi thiết bị không hỗ trợ (BR-13)
 */
public record PasswordLoginRequest(
    @Size(max = 100) String identifier,
    @Size(max = 128) String password,
    Boolean restoreAccount,
    @NotNull @Valid LoginDeviceRequest device,
    @Size(max = 8192) String attestationToken) {}
