package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Xác nhận xóa tài khoản ở APP-42 (AC-12, BR-10): tài khoản có mật khẩu gửi {@code password}, tài
 * khoản chưa có mật khẩu gửi {@code code}.
 *
 * @param password mật khẩu hiện tại (không ghi log)
 * @param code mã 6 số gửi tới email (không ghi log)
 */
public record DeleteAccountRequest(
    @Size(max = 100) String password,
    @Size(max = 10) String code,
    @NotNull @Valid LoginDeviceRequest device) {}
