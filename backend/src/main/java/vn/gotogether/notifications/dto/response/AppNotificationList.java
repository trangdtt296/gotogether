package vn.gotogether.notifications.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Một đoạn của hộp thông báo, mới nhất trước (APP-39).
 *
 * @param hasMore còn thông báo cũ hơn
 * @param unreadCount tổng số chưa đọc, gồm cả đoạn chưa tải
 */
public record AppNotificationList(List<AppNotification> items, boolean hasMore, int unreadCount) {

  /**
   * @param type mã MSG, app chọn biểu tượng theo đó; MANUAL là thông báo gửi từ ADM-21
   * @param title tiêu đề của thông báo gửi từ ADM-21; {@code null} với thông báo hệ thống
   * @param category công tắc ở APP-42
   * @param route màn đích trong app; {@code null} là không mở màn nào
   */
  public record AppNotification(
      long id,
      String type,
      String category,
      String title,
      String body,
      Instant createdAt,
      boolean read,
      String route) {}
}
