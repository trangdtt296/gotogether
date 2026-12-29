package vn.gotogether.notifications.dto.response;

/**
 * Số người nhận dự kiến (MSG-A21-01).
 *
 * @param recipientCount số người thấy thông báo trong APP-39
 * @param pushCount trong đó số người nhận đẩy: còn bật công tắc có máy đã cho phép thông báo và
 *     chưa đủ lượt (BR-03)
 * @param limitedCount số người có thể nhận đẩy nhưng đã đủ lượt, lần này chỉ thấy trong APP-39
 *     (BR-03)
 */
public record ManualPushPreview(int recipientCount, int pushCount, int limitedCount) {}
