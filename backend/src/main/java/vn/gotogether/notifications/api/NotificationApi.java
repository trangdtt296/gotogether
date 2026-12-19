package vn.gotogether.notifications.api;

import java.util.Map;

/** Thông báo cho module khác. */
public interface NotificationApi {

  /** Số thông báo chưa đọc (chấm đỏ trên chuông, APP-07 BR-09). */
  int countUnread(long userId);

  /**
   * Lưu vào hộp thông báo, rồi gửi đẩy sau khi giao dịch commit nếu người nhận bật công tắc "Đề
   * xuất, huy hiệu, voucher" (APP-42).
   *
   * @param route đường dẫn trong app mở khi bấm thông báo
   */
  void notifyProposalOrBadge(long userId, Message message, String route);

  /**
   * @param type mã MSG của thông báo
   * @param params giá trị điền vào chỗ trống {@code {tên}} của MSG
   */
  record Message(String type, Map<String, String> params) {}
}
