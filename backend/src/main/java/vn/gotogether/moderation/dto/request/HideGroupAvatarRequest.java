package vn.gotogether.moderation.dto.request;

/**
 * Ẩn ảnh nhóm vi phạm (ADM-17 A1).
 *
 * @param reason 10–300 ký tự (V-02)
 */
public record HideGroupAvatarRequest(String reason) {}
