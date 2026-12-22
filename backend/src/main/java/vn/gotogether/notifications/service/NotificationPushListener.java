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
              AND CASE ?
                    WHEN 'NEW_MISSION' THEN coalesce(s.new_mission_enabled, TRUE)
                    WHEN 'GROUP_ACTIVITY' THEN coalesce(s.group_activity_enabled, TRUE)
                    WHEN 'PROPOSAL_BADGE_VOUCHER'
                      THEN coalesce(s.proposal_badge_voucher_enabled, TRUE)
                    WHEN 'EVENT_TICKET' THEN coalesce(s.event_ticket_enabled, TRUE)
                    ELSE TRUE
                  END
            """,
            String.class,
            n.userId(),
            n.category().name());
    if (tokens.isEmpty()) {
      return;
    }
    PushResult result =
        sender.send(
            new PushMessage(
                tokens,
                NotificationInboxService.TITLE,
                n.body(),
                Map.of("route", n.route(), "id", String.valueOf(n.id()), "type", n.type())));
    result
        .invalidTokens()
        .forEach(
            t -> jdbc.update("UPDATE user_device SET push_token = NULL WHERE push_token = ?", t));
    if (result.successCount() > 0) {
      jdbc.update("UPDATE notification SET pushed_at = now() WHERE id = ?", n.id());
    }
  }
}
