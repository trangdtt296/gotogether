package vn.gotogether.auth.dto.response;

import java.time.Instant;

/**
 * Đã gửi mã mới (APP-04 A1).
 *
 * @param email email nhận mã, để hiện MSG-04-04
 * @param codeSentAt mã mới được gửi lúc này (giờ máy chủ)
 * @param codeExpiresAt mã mới hết hạn lúc này (BR-01)
 * @param resendAvailableAt được gửi lại tiếp từ lúc này (BR-02)
 */
public record ResendOtpResponse(
    String email, Instant codeSentAt, Instant codeExpiresAt, Instant resendAvailableAt) {}
