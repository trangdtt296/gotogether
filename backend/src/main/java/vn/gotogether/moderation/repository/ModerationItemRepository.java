package vn.gotogether.moderation.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.moderation.dto.response.ModerationItemDetail.PastViolation;
import vn.gotogether.moderation.dto.response.ModerationItemRow;
import vn.gotogether.moderation.dto.response.ModerationPendingCounts;
import vn.gotogether.moderation.dto.response.ReportedCompletion;
import vn.gotogether.shared.persistence.SearchText;

/** Hàng chờ và chi tiết báo cáo vi phạm (ADM-15). */
@Repository
@RequiredArgsConstructor
public class ModerationItemRepository {

  private static final String PENDING = "i.status IN ('NEW', 'IN_PROGRESS')";

  // Tham số: trạng thái lọc (3 lần)
  private static final String FILTER =
      " WHERE i.queue = ? AND (? = 'ALL' OR i.status = ? OR (? = 'PENDING' AND " + PENDING + "))";

  private static final String COMPLETION =
      """
      SELECT c.id, m.code, m.title, c.difficulty, c.points, g.name AS group_name,
             ct.name AS city_name, s.name AS season_name,
             s.finalized_at IS NOT NULL AS season_finalized,
             (SELECT count(*) FROM completion_participant p WHERE p.completion_id = c.id)
                 AS member_count,
             (SELECT count(*) FROM stamp t WHERE t.completion_id = c.id AND t.status = 'ACTIVE')
                 AS stamp_count,
             coalesce(u.display_name, u.username) AS submitted_by_name, c.submitted_by,
             u.username AS submitter_username, u.status AS submitter_status, c.completed_at,
             c.face_count, c.photo_hidden, c.status
      FROM mission_completion c
      JOIN mission m ON m.id = c.mission_id
      JOIN player_group g ON g.id = c.group_id
      JOIN city ct ON ct.id = c.city_id
      JOIN season s ON s.id = c.season_id
      JOIN app_user u ON u.id = c.submitted_by
      """;

  private final JdbcTemplate jdbc;

  /**
   * @param holderId người khác đang mở, đánh dấu còn hạn; không có thì {@code null}
   * @param completionId lượt hoàn thành đang gắn
   */
  public record Item(
      long id,
      String queue,
      String category,
      String description,
      Long reporterUserId,
      String reporterName,
      String reporterEmail,
      Instant sentAt,
      Instant dueAt,
      String status,
      String appVersion,
      String osVersion,
      String deviceModel,
      Long completionId,
      Long holderId,
      Long assignedAdminId,
      String internalNote,
      String responseText) {

    public boolean pending() {
      return "NEW".equals(status) || "IN_PROGRESS".equals(status);
    }

    /** Còn tài khoản, hoặc có email (gửi từ trang công khai ADM-24) để nhận trả lời (A4). */
    public boolean canReply() {
      return reporterUserId != null || reporterEmail != null;
    }
  }

  public ModerationPendingCounts pendingCounts() {
    return jdbc.queryForObject(
        "SELECT count(*) FILTER (WHERE i.queue = 'USER_REPORT') AS reports,"
            + " count(*) FILTER (WHERE i.queue = 'PHOTO_REMOVAL') AS removals"
            + " FROM moderation_item i WHERE "
            + PENDING,
        (rs, i) -> new ModerationPendingCounts(rs.getLong("reports"), rs.getLong("removals")));
  }

  public long count(String queue, String status) {
    Long n =
        jdbc.queryForObject(
            "SELECT count(*) FROM moderation_item i" + FILTER,
            Long.class,
            queue,
            status,
            status,
            status);
    return n == null ? 0 : n;
  }

  /** Mục còn chờ trước, trong đó Sự cố an toàn luôn ở đầu rồi tới hạn gần nhất (BR-04). */
  public List<ModerationItemRow> search(
      String queue,
      String status,
      long adminId,
      Instant now,
      Instant holdAfter,
      int limit,
      long offset) {
    return jdbc.query(
        "SELECT i.id, i.category, coalesce(u.display_name, u.username) AS reporter_name,"
            + " i.created_at, i.due_at, i.status, "
            + PENDING
            + " AND i.due_at < ? AS overdue,"
            + " (SELECT a.full_name FROM admin_account a WHERE a.id = i.assigned_admin_id"
            + "   AND a.id <> ? AND i.handling_since > ?) AS handler_name"
            + " FROM moderation_item i LEFT JOIN app_user u ON u.id = i.reporter_user_id"
            + FILTER
            + " ORDER BY ("
            + PENDING
            + ") DESC, ("
            + PENDING
            + " AND i.category IS NOT DISTINCT FROM 'SAFETY') DESC,"
            + " CASE WHEN "
            + PENDING
            + " THEN i.due_at END, i.created_at DESC, i.id LIMIT ? OFFSET ?",
        (rs, n) ->
            new ModerationItemRow(
                rs.getLong("id"),
                rs.getString("category"),
                rs.getString("reporter_name"),
                rs.getTimestamp("created_at").toInstant(),
                instant(rs, "due_at"),
                rs.getBoolean("overdue"),
                rs.getString("status"),
                rs.getString("handler_name")),
        Timestamp.from(now),
        adminId,
        Timestamp.from(holdAfter),
        queue,
        status,
        status,
        status,
        limit,
        offset);
  }

  public Optional<Item> find(long id, long adminId, Instant holdAfter) {
    return item(id, adminId, holdAfter, "");
  }

  /** Khóa dòng tới hết giao dịch. */
  public Optional<Item> lock(long id, long adminId, Instant holdAfter) {
    return item(id, adminId, holdAfter, " FOR UPDATE OF i");
  }

  private Optional<Item> item(long id, long adminId, Instant holdAfter, String suffix) {
    return jdbc
        .query(
            """
            SELECT i.*, coalesce(u.display_name, u.username) AS reporter_name,
                   CASE WHEN i.assigned_admin_id <> ? AND i.handling_since > ?
                        THEN i.assigned_admin_id END AS holder_id
            FROM moderation_item i LEFT JOIN app_user u ON u.id = i.reporter_user_id
            WHERE i.id = ?
            """
                + suffix,
            (rs, n) ->
                new Item(
                    rs.getLong("id"),
                    rs.getString("queue"),
                    rs.getString("category"),
                    rs.getString("description"),
                    rs.getObject("reporter_user_id", Long.class),
                    rs.getString("reporter_name"),
                    rs.getString("reporter_email"),
                    rs.getTimestamp("created_at").toInstant(),
                    instant(rs, "due_at"),
                    rs.getString("status"),
                    rs.getString("app_version"),
                    rs.getString("os_version"),
                    rs.getString("device_model"),
                    "COMPLETION".equals(rs.getString("target_type"))
                        ? rs.getObject("target_id", Long.class)
                        : null,
                    rs.getObject("holder_id", Long.class),
                    rs.getObject("assigned_admin_id", Long.class),
                    rs.getString("internal_note"),
                    rs.getString("response_text")),
            adminId,
            Timestamp.from(holdAfter),
            id)
        .stream()
        .findFirst();
  }

  /** Giữ hoặc gia hạn, trừ khi người khác đang giữ còn hạn; Mới thành Đang xử lý (BR-01, E1). */
  public void hold(long id, long adminId, Instant now, Instant holdAfter) {
    jdbc.update(
        "UPDATE moderation_item i SET status = 'IN_PROGRESS', assigned_admin_id = ?,"
            + " handling_since = ? WHERE i.id = ? AND "
            + PENDING
            + " AND (i.assigned_admin_id IS NULL OR i.assigned_admin_id = ?"
            + " OR i.handling_since IS NULL OR i.handling_since <= ?)",
        adminId,
        Timestamp.from(now),
        id,
        adminId,
        Timestamp.from(holdAfter));
  }

  public void release(long id, long adminId) {
    jdbc.update(
        "UPDATE moderation_item SET handling_since = NULL WHERE id = ? AND assigned_admin_id = ?",
        id,
        adminId);
  }

  public String adminName(long adminId) {
    return jdbc
        .queryForList("SELECT full_name FROM admin_account WHERE id = ?", String.class, adminId)
        .stream()
        .findFirst()
        .orElse("Người khác");
  }

  public void saveNote(long id, String note, String adminId, Instant now) {
    jdbc.update(
        "UPDATE moderation_item SET internal_note = ?, updated_at = ?, updated_by = ? WHERE id = ?",
        note,
        Timestamp.from(now),
        adminId,
        id);
  }

  public void linkCompletion(long id, Long completionId, String adminId, Instant now) {
    jdbc.update(
        "UPDATE moderation_item SET target_type = ?, target_id = ?, updated_at = ?, updated_by = ?"
            + " WHERE id = ?",
        completionId == null ? null : "COMPLETION",
        completionId,
        Timestamp.from(now),
        adminId,
        id);
  }

  public void moveToPhotoRemoval(long id, Instant dueAt, String adminId, Instant now) {
    jdbc.update(
        "UPDATE moderation_item SET queue = 'PHOTO_REMOVAL', due_at = ?, updated_at = ?,"
            + " updated_by = ? WHERE id = ?",
        Timestamp.from(dueAt),
        Timestamp.from(now),
        adminId,
        id);
  }

  /** Đóng mục không kèm trả lời. */
  public void close(long id, String adminId, Instant now) {
    jdbc.update(
        "UPDATE moderation_item SET status = 'CLOSED', closed_at = ?, handling_since = NULL,"
            + " updated_at = ?, updated_by = ? WHERE id = ?",
        Timestamp.from(now),
        Timestamp.from(now),
        adminId,
        id);
  }

  public void assign(long id, long adminId) {
    jdbc.update("UPDATE moderation_item SET assigned_admin_id = ? WHERE id = ?", adminId, id);
  }

  /**
   * @param itemId báo cáo liên quan, {@code null} khi thao tác không từ báo cáo (ADM-16)
   */
  public void addAction(
      Long itemId,
      String action,
      String targetType,
      long targetId,
      long adminId,
      String note,
      Instant now) {
    jdbc.update(
        "INSERT INTO moderation_action"
            + " (item_id, action, target_type, target_id, admin_id, note, occurred_at)"
            + " VALUES (?, ?, ?, ?, ?, ?, ?)",
        itemId,
        action,
        targetType,
        targetId,
        adminId,
        note,
        Timestamp.from(now));
  }

  public Optional<String> actionOf(long itemId) {
    return jdbc
        .queryForList(
            "SELECT action FROM moderation_action WHERE item_id = ? ORDER BY id DESC LIMIT 1",
            String.class,
            itemId)
        .stream()
        .findFirst();
  }

  public List<Long> attachmentIds(long itemId) {
    return jdbc.queryForList(
        "SELECT id FROM moderation_attachment WHERE item_id = ? ORDER BY sort_order",
        Long.class,
        itemId);
  }

  public Optional<String> attachmentKey(long itemId, long attachmentId) {
    return jdbc
        .queryForList(
            "SELECT file_url FROM moderation_attachment WHERE item_id = ? AND id = ?",
            String.class,
            itemId,
            attachmentId)
        .stream()
        .findFirst();
  }

  /** Khóa ảnh kép của lượt đang gắn với mục. */
  public Optional<String> completionPhotoKey(long itemId) {
    return jdbc
        .queryForList(
            """
            SELECT c.back_photo_url FROM moderation_item i
            JOIN mission_completion c ON c.id = i.target_id AND i.target_type = 'COMPLETION'
            WHERE i.id = ?
            """,
            String.class,
            itemId)
        .stream()
        .findFirst();
  }

  public Optional<ReportedCompletion> completion(long completionId) {
    return jdbc
        .query(COMPLETION + " WHERE c.id = ?", ModerationItemRepository::completion, completionId)
        .stream()
        .findFirst();
  }

  /** Tìm theo một phần tên nhóm hoặc đúng mã nhóm, mới nhất trước. */
  public List<ReportedCompletion> searchCompletions(String keyword, int limit) {
    return jdbc.query(
        COMPLETION
            + " WHERE "
            + SearchText.matches("g.name", keyword)
            + " OR g.invite_code = upper(?)"
            + " ORDER BY c.completed_at DESC, c.id DESC LIMIT ?",
        ModerationItemRepository::completion,
        SearchText.contains(keyword),
        keyword,
        limit);
  }

  /** Các lần ẩn ảnh, hủy lượt trước đây của cùng nhóm hoặc cùng người gửi ảnh. */
  public List<PastViolation> history(long completionId, long exceptItemId, int limit) {
    return jdbc.query(
        """
        SELECT a.action, m.title, g.name AS group_name, a.occurred_at
        FROM moderation_action a
        JOIN mission_completion c ON c.id = a.target_id
        JOIN mission_completion cur ON cur.id = ?
        JOIN mission m ON m.id = c.mission_id
        JOIN player_group g ON g.id = c.group_id
        WHERE a.target_type = 'COMPLETION' AND a.item_id IS DISTINCT FROM ?
          AND a.action IN ('HIDE_PHOTO', 'CANCEL_COMPLETION')
          AND (c.group_id = cur.group_id OR c.submitted_by = cur.submitted_by)
        ORDER BY a.occurred_at DESC, a.id DESC LIMIT ?
        """,
        (rs, i) ->
            new PastViolation(
                rs.getString("action"),
                rs.getString("title"),
                rs.getString("group_name"),
                rs.getTimestamp("occurred_at").toInstant()),
        completionId,
        exceptItemId,
        limit);
  }

  private static ReportedCompletion completion(ResultSet rs, int i) throws SQLException {
    return new ReportedCompletion(
        rs.getLong("id"),
        rs.getString("code"),
        rs.getString("title"),
        rs.getString("difficulty"),
        rs.getInt("points"),
        rs.getString("group_name"),
        rs.getString("city_name"),
        rs.getString("season_name"),
        rs.getBoolean("season_finalized"),
        rs.getInt("member_count"),
        rs.getInt("stamp_count"),
        rs.getLong("submitted_by"),
        rs.getString("submitted_by_name"),
        rs.getString("submitter_username"),
        rs.getString("submitter_status"),
        rs.getTimestamp("completed_at").toInstant(),
        rs.getInt("face_count"),
        rs.getBoolean("photo_hidden"),
        rs.getString("status"));
  }

  private static Instant instant(ResultSet rs, String column) throws SQLException {
    Timestamp t = rs.getTimestamp(column);
    return t == null ? null : t.toInstant();
  }
}
