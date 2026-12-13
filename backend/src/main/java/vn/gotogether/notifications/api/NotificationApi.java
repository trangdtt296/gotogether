package vn.gotogether.notifications.api;

/** Hộp thông báo cho module khác. */
public interface NotificationApi {

  /** Số thông báo chưa đọc (chấm đỏ trên chuông, APP-07 BR-09). */
  int countUnread(long userId);
}
