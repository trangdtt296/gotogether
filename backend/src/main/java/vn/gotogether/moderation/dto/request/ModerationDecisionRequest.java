package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Xác nhận xử lý (ADM-15 AC-01). Khóa tài khoản là khóa người gửi ảnh của lượt đang gắn (A3).
 *
 * @param note ghi chú nội bộ; khi khóa tài khoản là lý do khóa, 10–300 ký tự (ADM-16 V-01)
 * @param reply trả lời người báo cáo (V-01); trống thì mục chuyển "Đã đóng"
 */
public record ModerationDecisionRequest(
    @NotNull Action action, @Size(max = 500) String note, String reply) {

  public enum Action {
    HIDE_PHOTO,
    CANCEL_COMPLETION,
    LOCK_ACCOUNT,
    DISMISS
  }
}
