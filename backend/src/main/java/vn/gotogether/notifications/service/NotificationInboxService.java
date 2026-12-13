package vn.gotogether.notifications.service;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import vn.gotogether.notifications.api.NotificationApi;

/** Hộp thông báo của người dùng (APP-39). */
@Service
@RequiredArgsConstructor
class NotificationInboxService implements NotificationApi {

  private final JdbcTemplate jdbc;

  @Override
  public int countUnread(long userId) {
    Integer count =
        jdbc.queryForObject(
            "SELECT COUNT(*) FROM notification WHERE user_id = ? AND read_at IS NULL",
            Integer.class,
            userId);
    return count == null ? 0 : count;
  }
}
