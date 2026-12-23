package vn.gotogether.moderation.dto.request;

/**
 * Khóa hoặc mở khóa tài khoản (ADM-16 AC-01, AC-02).
 *
 * @param reason 10–300 ký tự (V-01)
 */
public record LockUserRequest(String reason) {}
