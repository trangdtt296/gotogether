package vn.gotogether.auth.dto.response;

import java.time.Instant;

/**
 * Đã gửi mã đặt lại mật khẩu (APP-48 luồng chính bước 5), dữ liệu cho APP-04 luồng 2.
 *
 * @param email email nhận mã (đã bỏ khoảng trắng, chữ thường)
 * @param codeSentAt mã được gửi lúc này (giờ máy chủ)
 * @param codeExpiresAt mã hết hạn lúc này (BR-01 của APP-04)
 * @param resendAvailableAt được bấm "Gửi lại mã" từ lúc này (BR-02 của APP-04)
 */
public record ForgotPasswordResponse(
    String email, Instant codeSentAt, Instant codeExpiresAt, Instant resendAvailableAt) {}
