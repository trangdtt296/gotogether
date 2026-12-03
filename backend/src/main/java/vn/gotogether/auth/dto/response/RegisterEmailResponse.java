package vn.gotogether.auth.dto.response;

import java.time.Instant;

/**
 * Đã gửi mã xác nhận đăng ký (APP-49 luồng chính bước 6), dữ liệu cho APP-04 luồng 1.
 *
 * @param email email nhận mã (đã bỏ khoảng trắng, chữ thường)
 * @param codeExpiresAt mã hết hạn lúc này (BR-01 của APP-04)
 * @param resendAvailableAt được bấm "Gửi lại mã" từ lúc này (BR-02 của APP-04)
 */
public record RegisterEmailResponse(
    String email, Instant codeExpiresAt, Instant resendAvailableAt) {}
