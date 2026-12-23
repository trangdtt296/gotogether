package vn.gotogether.moderation.dto.request;

/**
 * Gắn lượt hoàn thành bị báo cáo (ADM-15 A5).
 *
 * @param completionId {@code null} là bỏ gắn
 */
public record ModerationCompletionRequest(Long completionId) {}
