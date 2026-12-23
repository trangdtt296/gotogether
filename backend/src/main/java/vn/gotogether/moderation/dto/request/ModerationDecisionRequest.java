package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Xác nhận xử lý (ADM-15 AC-01). Khóa tài khoản làm ở ADM-16 (KAN-86).
 *
 * @param note ghi chú nội bộ
 * @param reply trả lời người báo cáo (V-01); trống thì mục chuyển "Đã đóng"
 */
public record ModerationDecisionRequest(
    @NotNull Action action, @Size(max = 500) String note, String reply) {

  public enum Action {
    HIDE_PHOTO,
    CANCEL_COMPLETION,
    DISMISS
  }
}
