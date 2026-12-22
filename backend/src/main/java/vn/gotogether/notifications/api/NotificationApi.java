package vn.gotogether.notifications.api;

import java.util.Map;

/** Thông báo cho module khác. */
public interface NotificationApi {

  /** Tài khoản đã xóa vĩnh viễn (APP-42 BR-03, KAN-21): xóa mọi thông báo của người dùng. */
  void deleteAll(long userId);

  /** Số thông báo chưa đọc (chấm đỏ trên chuông, APP-07 BR-09). */
  int countUnread(long userId);

  /**
   * Lưu vào hộp thông báo, rồi gửi đẩy sau khi giao dịch commit nếu người nhận bật công tắc của
   * nhóm đó ở APP-42 (BR-01, BR-04 của APP-39).
   *
   * @param route đường dẫn trong app mở khi bấm thông báo
   */
  void send(long userId, Category category, Message message, String route);

  /** Công tắc ở APP-42; {@code ALWAYS} là nhóm luôn gửi (BR-05 của APP-39). */
  enum Category {
    NEW_MISSION,
    GROUP_ACTIVITY,
    PROPOSAL_BADGE_VOUCHER,
    EVENT_TICKET,
    ALWAYS
  }

  /**
   * @param type mã MSG của thông báo
   * @param params giá trị điền vào chỗ trống {@code {tên}} của MSG
   */
  record Message(String type, Map<String, String> params) {}
}
