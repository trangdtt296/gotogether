package vn.gotogether.notifications.dto.response;

/**
 * Số người nhận dự kiến (MSG-A21-01).
 *
 * @param recipientCount số người thấy thông báo trong APP-39
 * @param pushCount trong đó số người nhận đẩy: còn bật công tắc và có máy đã cho phép thông báo
 * @param limitedCount số người thuộc đối tượng nhưng bị bỏ qua vì đã đủ số thông báo (BR-03)
 */
public record ManualPushPreview(int recipientCount, int pushCount, int limitedCount) {}
