package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Gửi lại mã tới cùng email, cùng mục đích (APP-04 AC-04, A1).
 *
 * @param email email đã nhận mã
 * @param flow luồng 1 (đăng ký) hoặc 2 (đặt lại mật khẩu)
 * @param device thiết bị, để tính giới hạn gửi mã theo thiết bị / IP (BR-03, QĐ-73)
 */
public record ResendOtpRequest(
    @NotNull @Size(max = 150) String email,
    @NotNull OtpFlow flow,
    @NotNull @Valid LoginDeviceRequest device) {}
