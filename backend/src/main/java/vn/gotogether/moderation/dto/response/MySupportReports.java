package vn.gotogether.moderation.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Báo cáo của tôi (APP-43 A3), mới nhất trên cùng.
 *
 * @param accountCode mã tài khoản {@code GT-xxxxxx} hiện ở dòng ghi chú (BR-05)
 */
public record MySupportReports(String accountCode, List<MySupportReport> items) {

  /**
   * @param status NEW, IN_PROGRESS, RESPONDED, CLOSED (BR-08)
   * @param responseText phản hồi của đội vận hành; {@code null} khi chưa trả lời
   */
  public record MySupportReport(
      long id,
      String category,
      String description,
      String status,
      Instant submittedAt,
      String responseText,
      Instant respondedAt) {}
}
