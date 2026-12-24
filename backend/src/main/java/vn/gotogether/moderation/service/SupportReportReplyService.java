package vn.gotogether.moderation.service;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.moderation.domain.ReportCategory;
import vn.gotogether.moderation.repository.SupportReportRepository;
import vn.gotogether.moderation.repository.SupportReportRepository.AnsweredReport;
import vn.gotogether.moderation.service.PhotoRemovalReplyNotifier.PhotoRemovalAnswered;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/**
 * Trả lời người báo cáo (ADM-15 A4, APP-43 BR-08). Gọi từ {@link ModerationReviewService}, nơi khóa
 * mục và ghi nhật ký quản trị.
 */
@Service
@RequiredArgsConstructor
public class SupportReportReplyService {

  private static final int REPLY_MIN = 10;
  private static final int REPLY_MAX = 1000;

  private final SupportReportRepository repository;
  private final NotificationApi notifications;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /**
   * @param admin id tài khoản của người trả lời
   */
  @Transactional
  public void reply(long reportId, String rawText, String admin) {
    String text = rawText == null ? "" : rawText.strip();
    int length = text.codePointCount(0, text.length());
    if (length < REPLY_MIN || length > REPLY_MAX) {
      throw new BusinessException(MsgCode.MSG_A15_04);
    }
    AnsweredReport report =
        repository
            .answer(reportId, text, admin, Instant.now(clock))
            .orElseThrow(() -> new NotFoundException("Báo cáo không còn chờ trả lời."));
    // Người gửi đã xóa tài khoản: vẫn ghi trả lời, không có ai để báo
    if (report.reporterUserId() == null) {
      // ADM-24 A1: gửi từ trang công khai thì trả lời qua email
      if (report.reporterEmail() != null) {
        publisher.publishEvent(new PhotoRemovalAnswered(reportId, report.reporterEmail(), text));
      }
      return;
    }
    // APP-39 BR-05: luôn gửi, không theo công tắc nào
    notifications.send(
        report.reporterUserId(),
        Category.ALWAYS,
        new Message(
            "MSG-43-10", Map.of("danh mục", ReportCategory.valueOf(report.category()).label())),
        "/settings/support/reports?id=" + reportId);
  }
}
