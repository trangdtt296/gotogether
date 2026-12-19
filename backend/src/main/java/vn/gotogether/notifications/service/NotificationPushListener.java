package vn.gotogether.notifications.service;

import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.notifications.service.push.PushSender;
import vn.gotogether.notifications.service.push.PushSender.PushMessage;
import vn.gotogether.notifications.service.push.PushSender.PushResult;

/** Gửi đẩy sau khi giao dịch commit, trên luồng riêng để không làm chậm thao tác gốc. */
@Component
@RequiredArgsConstructor
class NotificationPushListener {

  private final JdbcTemplate jdbc;
  private final PushSender sender;

  @Async
  @TransactionalEventListener
  void push(NotificationCreated n) {
    // APP-42: tắt công tắc thì chỉ lưu trong hộp thông báo
    List<String> tokens =
        jdbc.queryForList(
            """
            SELECT d.push_token FROM user_device d
            LEFT JOIN user_notification_setting s ON s.user_id = d.user_id
            WHERE d.user_id = ? AND d.push_token IS NOT NULL
              AND coalesce(s.proposal_badge_voucher_enabled, TRUE)
            """,
            String.class,
            n.userId());
    if (tokens.isEmpty()) {
      return;
    }
    PushResult result =
        sender.send(
            new PushMessage(
                tokens, NotificationInboxService.TITLE, n.body(), Map.of("route", n.route())));
    result
        .invalidTokens()
        .forEach(
            t -> jdbc.update("UPDATE user_device SET push_token = NULL WHERE push_token = ?", t));
    if (result.successCount() > 0) {
      jdbc.update("UPDATE notification SET pushed_at = now() WHERE id = ?", n.id());
    }
  }
}
