package vn.gotogether.notifications.service;

import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.notifications.dto.response.AppNotificationList;
import vn.gotogether.notifications.dto.response.AppNotificationList.AppNotification;

/** APP-39 Thông báo. Mọi câu lệnh đều lọc theo người đang đăng nhập. */
@Service
@RequiredArgsConstructor
public class AppNotificationService {

  private static final int PAGE_SIZE = 30;

  private final JdbcTemplate jdbc;
  private final NotificationInboxService inbox;

  /**
   * @param before id thông báo cũ nhất đã tải; {@code null} lấy từ mới nhất. Dùng mốc id nên thông
   *     báo mới đến không làm lệch đoạn sau (mục 10).
   */
  @Transactional(readOnly = true)
  public AppNotificationList list(long userId, Long before) {
    List<AppNotification> rows =
        jdbc.query(
            """
            SELECT id, notif_type, category, body,
                   CASE WHEN campaign_id IS NOT NULL THEN title END AS title, created_at, read_at IS NOT NULL AS read,
                   target_params ->> 'route' AS route
            FROM notification
            WHERE user_id = ? AND created_at > now() - make_interval(days => ?) AND id < ?
            ORDER BY id DESC
            LIMIT ?
            """,
            (rs, i) ->
                new AppNotification(
                    rs.getLong("id"),
                    rs.getString("notif_type"),
                    rs.getString("category"),
                    rs.getString("title"),
                    rs.getString("body"),
                    rs.getTimestamp("created_at").toInstant(),
                    rs.getBoolean("read"),
                    rs.getString("route")),
            userId,
            NotificationCleaner.KEEP_DAYS,
            before == null ? Long.MAX_VALUE : before,
            PAGE_SIZE + 1);
    return new AppNotificationList(
        rows.stream().limit(PAGE_SIZE).toList(),
        rows.size() > PAGE_SIZE,
        inbox.countUnread(userId));
  }

  /** AC-01. */
  @Transactional
  public void markRead(long userId, long id) {
    jdbc.update(
        "UPDATE notification SET read_at = now() WHERE id = ? AND user_id = ? AND read_at IS NULL",
        id,
        userId);
    // ADM-21: số người mở, mỗi người tính một lần, không tính "Đọc hết"
    jdbc.queryForList(
            "UPDATE notification SET opened_at = now()"
                + " WHERE id = ? AND user_id = ? AND campaign_id IS NOT NULL AND opened_at IS NULL"
                + " RETURNING campaign_id",
            Long.class,
            id,
            userId)
        .forEach(
            campaignId ->
                jdbc.update(
                    "UPDATE notification_campaign SET opened_count = opened_count + 1 WHERE id = ?",
                    campaignId));
  }

  /** AC-02, A1. */
  @Transactional
  public void markAllRead(long userId) {
    jdbc.update(
        "UPDATE notification SET read_at = now() WHERE user_id = ? AND read_at IS NULL", userId);
  }
}
