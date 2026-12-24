package vn.gotogether.groups.api;

/** Xử lý nội dung vi phạm của nhóm (ADM-17 A1). Chạy trong giao dịch của bên gọi. */
public interface GroupModerationApi {

  /**
   * Đặt lại tên theo quy tắc APP-12 (V-01) và báo trưởng nhóm (MSG-39-13).
   *
   * @return tên trước và sau khi đổi
   */
  Renamed rename(long groupId, String newName);

  /** Ẩn ảnh nhóm, app dùng ảnh mặc định, và báo trưởng nhóm (MSG-39-14). */
  void hideAvatar(long groupId);

  /** Số yêu cầu vào nhóm đang chờ, đã bỏ yêu cầu hết hạn (APP-16 BR-10). */
  int pendingRequestCount(long groupId);

  record Renamed(String before, String after) {}
}
