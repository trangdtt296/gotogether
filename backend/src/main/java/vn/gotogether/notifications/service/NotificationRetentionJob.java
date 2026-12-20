package vn.gotogether.notifications.service;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** APP-39 BR-02: giữ thông báo 90 ngày, sau đó xóa. */
@Component
@RequiredArgsConstructor
class NotificationRetentionJob {

  static final int KEEP_DAYS = 90;

  private final JdbcTemplate jdbc;

  @Scheduled(cron = "0 30 3 * * *", zone = "Asia/Ho_Chi_Minh")
  void deleteExpired() {
    jdbc.update(
        "DELETE FROM notification WHERE created_at <= now() - make_interval(days => ?)", KEEP_DAYS);
  }
}
