package vn.gotogether.checkins.api;

/** Xử lý lượt hoàn thành vi phạm (ADM-15 A1, A2). Nơi gọi kiểm tra quyền và ghi nhật ký. */
public interface CompletionModerationApi {

  /** A2: ẩn ảnh kép khỏi Album, Chi tiết tem, Poster; tem và điểm giữ nguyên. */
  void hidePhoto(long completionId);

  /**
   * A1: hủy lượt. Nhóm mất điểm, người nhận tem bị gỡ tem và nhận MSG-39-12. Mùa đã chốt thì từ
   * chối bằng MSG-A15-05. Nhóm làm lại được nhiệm vụ nếu tuần còn hạn.
   *
   * @param adminId tài khoản quản trị thao tác
   * @param reason ghi chú nội bộ, có thể {@code null}
   */
  void cancel(long completionId, String adminId, String reason);
}
