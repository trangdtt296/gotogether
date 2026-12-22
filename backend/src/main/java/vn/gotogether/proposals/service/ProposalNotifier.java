package vn.gotogether.proposals.service;

import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;

/** APP-31 BR-02: mỗi lần đổi trạng thái, người gửi nhận MSG-31-01; bấm vào mở APP-44. */
@Component
@RequiredArgsConstructor
class ProposalNotifier {

  private static final Map<String, String> STATUS_LABELS =
      Map.of(
          "NEEDS_INFO", "Cần bổ sung",
          "APPROVED", "Đã duyệt",
          "SCHEDULED", "Đã lên lịch",
          "REJECTED", "Từ chối",
          "WITHDRAWN", "Đã rút",
          "SUBMITTED", "Đã gửi");

  private final NotificationApi notifications;

  static String label(String status) {
    return STATUS_LABELS.getOrDefault(status, status);
  }

  void statusChanged(long userId, long proposalId, String title, String status) {
    notifications.send(
        userId,
        Category.PROPOSAL_BADGE_VOUCHER,
        new Message("MSG-31-01", Map.of("tên", title, "trạng thái", label(status))),
        "/me/proposals/" + proposalId);
  }
}
