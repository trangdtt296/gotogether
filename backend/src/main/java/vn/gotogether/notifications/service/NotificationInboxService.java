package vn.gotogether.notifications.service;

import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.MessageSource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.notifications.api.NotificationApi;

/** Hộp thông báo của người dùng (APP-39). */
@Service
@RequiredArgsConstructor
class NotificationInboxService implements NotificationApi {

  static final String TITLE = "GoTogether";

  private final JdbcTemplate jdbc;
  private final MessageSource messages;
  private final ApplicationEventPublisher events;

  @Override
  public void deleteAll(long userId) {
    jdbc.update("DELETE FROM notification WHERE user_id = ?", userId);
  }

  @Override
  public int countUnread(long userId) {
    Integer count =
        jdbc.queryForObject(
            "SELECT COUNT(*) FROM notification WHERE user_id = ? AND read_at IS NULL"
                + " AND created_at > now() - make_interval(days => ?)",
            Integer.class,
            userId,
            NotificationRetentionJob.KEEP_DAYS);
    return count == null ? 0 : count;
  }

  @Override
  @Transactional
  public void send(long userId, Category category, Message message, String route) {
    String body = messages.getMessage(message.type(), null, java.util.Locale.of("vi"));
    for (Map.Entry<String, String> p : message.params().entrySet()) {
      body = body.replace("{" + p.getKey() + "}", p.getValue());
    }
    Long id =
        jdbc.queryForObject(
            """
            INSERT INTO notification
                (user_id, notif_type, category, title, body, target_params)
            VALUES (?, ?, ?, ?, ?, jsonb_build_object('route', ?::text))
            RETURNING id
            """,
            Long.class,
            userId,
            message.type(),
            category.name(),
            TITLE,
            body,
            route);
    events.publishEvent(
        new NotificationCreated(
            id == null ? 0 : id, userId, message.type(), category, body, route));
  }
}
