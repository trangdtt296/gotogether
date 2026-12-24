package vn.gotogether.moderation.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Chi tiết một mục (ADM-15 luồng chính 2).
 *
 * @param reporterEmail email liên hệ của yêu cầu gửi từ trang công khai (ADM-24 A1)
 * @param canReply người gửi còn tài khoản, hoặc để lại email, để nhận trả lời (A4)
 * @param handlerName người khác đang mở mục này, khi đó chỉ được xem (E1)
 * @param history vi phạm trước đây của nhóm hoặc người gửi ảnh của lượt đang gắn
 * @param action hành động đã thực hiện, {@code null} khi chưa xử lý
 */
public record ModerationItemDetail(
    long id,
    String queue,
    String category,
    String description,
    String reporterName,
    String reporterCode,
    String reporterEmail,
    boolean canReply,
    Instant sentAt,
    Instant dueAt,
    boolean overdue,
    String status,
    String appVersion,
    String osVersion,
    String deviceModel,
    List<Long> attachmentIds,
    ReportedCompletion completion,
    List<PastViolation> history,
    String handlerName,
    String internalNote,
    String responseText,
    String action,
    String handledByName) {

  /** Một lần bị ẩn ảnh hoặc hủy lượt. */
  public record PastViolation(
      String action, String missionTitle, String groupName, Instant occurredAt) {}
}
