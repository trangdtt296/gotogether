package vn.gotogether.notifications.service.push;

import java.util.List;
import java.util.Map;

/**
 * Gửi push notification tới máy của người dùng (KAN-16). Dev: chỉ ghi log ({@link LogPushSender}).
 * Prod: Firebase Cloud Messaging ({@link FcmPushSender}); máy iOS nhận qua APNs bằng khóa APNs đã
 * tải lên Firebase.
 *
 * <p>Việc chọn ai nhận, công tắc thông báo (APP-42) và lưu lịch sử thông báo (APP-39) do module
 * notifications xử lý trước khi gọi lớp này.
 */
public interface PushSender {

  /**
   * Gửi nhiều thông báo một lượt (ADM-21), mỗi phần tử có dữ liệu riêng.
   *
   * @return kết quả theo đúng thứ tự {@code messages}
   */
  List<PushResult> sendAll(List<PushMessage> messages);

  default PushResult send(PushMessage message) {
    return sendAll(List.of(message)).getFirst();
  }

  /**
   * @param tokens Firebase Installation ID (FID) của từng máy, lấy từ {@code
   *     user_device.push_token}
   * @param data dữ liệu kèm theo để app mở đúng màn hình (vd đường dẫn trong app)
   */
  record PushMessage(List<String> tokens, String title, String body, Map<String, String> data) {

    public PushMessage {
      tokens = List.copyOf(tokens);
      data = data == null ? Map.of() : Map.copyOf(data);
    }
  }

  /**
   * @param invalidTokens FID không còn dùng được (gỡ app, hết hạn); bên gọi xóa khỏi {@code
   *     user_device}
   */
  record PushResult(int successCount, List<String> invalidTokens) {}
}
