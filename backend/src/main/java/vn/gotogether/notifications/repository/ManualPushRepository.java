package vn.gotogether.notifications.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.notifications.domain.Audience;
import vn.gotogether.notifications.dto.request.ManualPushRequest;
import vn.gotogether.notifications.dto.response.ManualPushPreview;
import vn.gotogether.notifications.dto.response.ManualPushRow;

/** Truy vấn cho gửi thông báo thủ công (ADM-21). */
@Repository
@RequiredArgsConstructor
public class ManualPushRepository {

  /** Khóa giao dịch: hai admin gửi cùng lúc không làm ai nhận quá giới hạn BR-03. */
  private static final long SEND_LOCK = 21_0003L;

  /** BR-01: công tắc APP-42 của loại thông báo, mặc định bật. */
  private static final String SWITCH_ON =
      """
      CASE CAST(? AS text)
        WHEN 'NEW_MISSION' THEN coalesce(s.new_mission_enabled, TRUE)
        WHEN 'GROUP_ACTIVITY' THEN coalesce(s.group_activity_enabled, TRUE)
        ELSE coalesce(s.proposal_badge_voucher_enabled, TRUE)
      END
      """;

  /** BR-03: số thông báo thủ công đã đẩy tới máy của một người từ một mốc thời gian. */
  private static final String RECENT_PUSHES =
      """
      (SELECT count(*) FROM notification r
        WHERE r.user_id = %s AND r.campaign_id IS NOT NULL AND r.pushed_at > ?)
      """;

  private final JdbcTemplate jdbc;

  /** Một máy cần gửi đẩy. */
  public record Delivery(long notificationId, String token) {}

  /** Nội dung chung của một lần gửi. */
  public record Campaign(String category, String title, String body) {}

  private record Query(String sql, List<Object> args) {}

  public void lockSending() {
    jdbc.query("SELECT pg_advisory_xact_lock(?)", rs -> {}, SEND_LOCK);
  }

  public Optional<Long> findByClientRequest(UUID clientRequestId) {
    return jdbc
        .queryForList(
            "SELECT id FROM notification_campaign WHERE client_request_id = ?",
            Long.class,
            clientRequestId)
        .stream()
        .findFirst();
  }

  public boolean cityExists(long cityId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM city WHERE id = ?)", Boolean.class, cityId));
  }

  /** Người thuộc đối tượng: tài khoản đang hoạt động, đã xong hồ sơ (BR-07). */
  private static Query audience(Audience audience, Long cityId) {
    List<Object> args = new ArrayList<>();
    String member = "SELECT 1 FROM group_member m WHERE m.user_id = u.id AND m.left_at IS NULL";
    String filter =
        switch (audience) {
          case ALL -> "";
          case CITY -> {
            args.add(cityId);
            args.add(cityId);
            yield " AND (u.main_city_id = ? OR EXISTS (" + member + " AND m.city_id = ?))";
          }
          case GROUP_MEMBERS -> " AND EXISTS (" + member + ")";
          case NO_GROUP -> " AND NOT EXISTS (" + member + ")";
        };
    return new Query(
        """
        SELECT u.id AS user_id
          FROM app_user u
         WHERE u.status = 'ACTIVE' AND u.profile_completed_at IS NOT NULL
        """
            + filter,
        args);
  }

  public ManualPushPreview preview(ManualPushRequest body, Instant since, int limit) {
    Query a = audience(body.audience(), body.cityId());
    List<Object> args = new ArrayList<>(a.args());
    args.addAll(List.of(Timestamp.from(since), body.category(), limit, limit));
    return jdbc.queryForObject(
        "WITH a AS ("
            + a.sql()
            + "), p AS (SELECT "
            + RECENT_PUSHES.formatted("a.user_id")
            + " AS recent FROM a LEFT JOIN user_notification_setting s ON s.user_id = a.user_id"
            + " WHERE "
            + SWITCH_ON
            + " AND EXISTS (SELECT 1 FROM user_device d"
            + "   WHERE d.user_id = a.user_id AND d.push_token IS NOT NULL))"
            + " SELECT (SELECT count(*) FROM a) AS recipients,"
            + " count(*) FILTER (WHERE p.recent < ?) AS pushes,"
            + " count(*) FILTER (WHERE p.recent >= ?) AS limited FROM p",
        (rs, i) ->
            new ManualPushPreview(
                rs.getInt("recipients"), rs.getInt("pushes"), rs.getInt("limited")),
        args.toArray());
  }

  public long addCampaign(ManualPushRequest body, Instant now, String accountId) {
    Timestamp at = Timestamp.from(now);
    return jdbc.queryForObject(
        """
        INSERT INTO notification_campaign
            (kind, audience_type, audience_city_id, category, title, body, target_screen,
             scheduled_at, sent_at, status, recipient_count, client_request_id, created_at,
             created_by)
        VALUES ('MANUAL', ?, ?, ?, ?, ?, ?, ?, ?, 'SENDING', 0, ?, ?, ?)
        RETURNING id
        """,
        Long.class,
        body.audience().name(),
        body.audience() == Audience.CITY ? body.cityId() : null,
        body.category(),
        body.title(),
        body.body(),
        body.target().getScreen(),
        at,
        at,
        body.clientRequestId(),
        at,
        accountId);
  }

  /**
   * Lưu vào hộp thông báo của từng người (APP-39), kể cả người tắt công tắc hoặc đủ lượt (BR-01,
   * BR-03).
   */
  public int addNotifications(long campaignId, String type, ManualPushRequest body, Instant now) {
    Query a = audience(body.audience(), body.cityId());
    List<Object> args = new ArrayList<>();
    args.addAll(
        List.of(
            type,
            body.category(),
            body.title(),
            body.body(),
            body.target().getScreen(),
            body.target().getRoute(),
            campaignId,
            Timestamp.from(now)));
    args.addAll(a.args());
    int count =
        jdbc.update(
            """
            INSERT INTO notification
                (user_id, notif_type, category, title, body, target_screen, target_params,
                 campaign_id, created_at)
            SELECT a.user_id, ?, ?, ?, ?, ?, jsonb_build_object('route', CAST(? AS text)), ?, ?
              FROM (
            """
                + a.sql()
                + ") a",
            args.toArray());
    jdbc.update(
        "UPDATE notification_campaign SET recipient_count = ? WHERE id = ?", count, campaignId);
    return count;
  }

  public Campaign campaign(long id) {
    return jdbc.queryForObject(
        "SELECT category, title, body FROM notification_campaign WHERE id = ?",
        (rs, i) ->
            new Campaign(rs.getString("category"), rs.getString("title"), rs.getString("body")),
        id);
  }

  /** Các thông báo tiếp theo của lần gửi, theo thứ tự id. */
  public List<Long> notificationIds(long campaignId, long afterId, int size) {
    return jdbc.queryForList(
        "SELECT id FROM notification WHERE campaign_id = ? AND id > ? ORDER BY id LIMIT ?",
        Long.class,
        campaignId,
        afterId,
        size);
  }

  /**
   * Máy nhận đẩy trong đoạn thông báo {@code (afterId, lastId]}; bỏ người tắt công tắc (BR-01) và
   * người đã được đẩy đủ {@code limit} thông báo từ {@code since} (BR-03).
   */
  public List<Delivery> deliveries(
      long campaignId, String category, long afterId, long lastId, Instant since, int limit) {
    return jdbc.query(
        """
        SELECT n.id, d.push_token
          FROM notification n
          JOIN user_device d ON d.user_id = n.user_id AND d.push_token IS NOT NULL
          LEFT JOIN user_notification_setting s ON s.user_id = n.user_id
         WHERE n.campaign_id = ? AND n.id > ? AND n.id <= ? AND
        """
            + SWITCH_ON
            + " AND "
            + RECENT_PUSHES.formatted("n.user_id")
            + " < ? ORDER BY n.id",
        (rs, i) -> new Delivery(rs.getLong(1), rs.getString(2)),
        campaignId,
        afterId,
        lastId,
        category,
        Timestamp.from(since),
        limit);
  }

  public void markPushed(long campaignId, List<Long> notificationIds) {
    jdbc.batchUpdate(
        "UPDATE notification SET pushed_at = now() WHERE id = ?",
        notificationIds.stream().map(id -> new Object[] {id}).toList());
    jdbc.update(
        "UPDATE notification_campaign SET pushed_count = pushed_count + ? WHERE id = ?",
        notificationIds.size(),
        campaignId);
  }

  public void finish(long campaignId, String status) {
    jdbc.update(
        "UPDATE notification_campaign SET status = ?, updated_at = now() WHERE id = ?",
        status,
        campaignId);
  }

  public long countHistory() {
    return jdbc.queryForObject(
        "SELECT count(*) FROM notification_campaign WHERE kind = 'MANUAL'", Long.class);
  }

  /**
   * @param stalledBefore lần gửi còn SENDING từ trước mốc này coi như bị gián đoạn (máy chủ tắt)
   */
  public List<ManualPushRow> history(int limit, long offset, Instant stalledBefore) {
    return jdbc.query(
        """
        SELECT k.id, k.sent_at, coalesce(a.full_name, '') AS sender, k.audience_type,
               c.name AS city_name, k.category, k.title, k.body, k.target_screen,
               CASE WHEN k.status = 'SENDING' AND k.sent_at < ? THEN 'FAILED' ELSE k.status END
                 AS status,
               k.recipient_count, k.pushed_count, k.opened_count
          FROM notification_campaign k
          LEFT JOIN admin_account a ON a.id::text = k.created_by
          LEFT JOIN city c ON c.id = k.audience_city_id
         WHERE k.kind = 'MANUAL'
         ORDER BY k.id DESC
         LIMIT ? OFFSET ?
        """,
        (rs, i) ->
            new ManualPushRow(
                rs.getLong("id"),
                rs.getTimestamp("sent_at").toInstant(),
                rs.getString("sender"),
                Audience.valueOf(rs.getString("audience_type")),
                rs.getString("city_name"),
                rs.getString("category"),
                rs.getString("title"),
                rs.getString("body"),
                rs.getString("target_screen"),
                rs.getString("status"),
                rs.getInt("recipient_count"),
                rs.getInt("pushed_count"),
                rs.getInt("opened_count")),
        Timestamp.from(stalledBefore),
        limit,
        offset);
  }
}
