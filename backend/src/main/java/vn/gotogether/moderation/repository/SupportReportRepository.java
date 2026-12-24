package vn.gotogether.moderation.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.moderation.dto.response.MySupportReports.MySupportReport;

/**
 * Báo cáo người dùng gửi từ APP-43, nằm trong hàng chờ {@code moderation_item} của ADM-15. Báo cáo
 * APP-43 luôn có danh mục, kể cả khi admin đã chuyển sang hàng chờ gỡ ảnh.
 */
@Repository
@RequiredArgsConstructor
public class SupportReportRepository {

  private final JdbcTemplate jdbc;

  /** Nội dung ghi xuống khi gửi báo cáo. */
  public record NewReport(
      long userId,
      UUID clientRequestId,
      String category,
      String description,
      String appVersion,
      String osVersion,
      String deviceModel,
      Instant submittedAt,
      Instant dueAt) {}

  /**
   * @param reporterUserId {@code null} khi người gửi đã xóa tài khoản hoặc gửi từ trang công khai
   * @param reporterEmail chỉ có ở yêu cầu gửi từ trang công khai (ADM-24 A1)
   */
  public record AnsweredReport(Long reporterUserId, String reporterEmail, String category) {}

  /** Khóa dòng người dùng để đếm giới hạn đúng khi gửi song song (BR-06). */
  public void lockUser(long userId) {
    jdbc.queryForList("SELECT id FROM app_user WHERE id = ? FOR UPDATE", userId);
  }

  public Optional<Long> findByClientRequest(long userId, UUID clientRequestId) {
    return jdbc
        .queryForList(
            "SELECT id FROM moderation_item WHERE reporter_user_id = ? AND client_request_id = ?",
            Long.class,
            userId,
            clientRequestId)
        .stream()
        .findFirst();
  }

  public int countSince(long userId, Instant since) {
    Integer n =
        jdbc.queryForObject(
            "SELECT count(*) FROM moderation_item"
                + " WHERE reporter_user_id = ? AND category IS NOT NULL AND created_at > ?",
            Integer.class,
            userId,
            Timestamp.from(since));
    return n == null ? 0 : n;
  }

  public long insert(NewReport r) {
    Long id =
        jdbc.queryForObject(
            """
            INSERT INTO moderation_item
                (queue, reporter_user_id, client_request_id, category, description, app_version,
                 os_version, device_model, due_at, created_at)
            VALUES ('USER_REPORT', ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
            """,
            Long.class,
            r.userId(),
            r.clientRequestId(),
            r.category(),
            r.description(),
            r.appVersion(),
            r.osVersion(),
            r.deviceModel(),
            Timestamp.from(r.dueAt()),
            Timestamp.from(r.submittedAt()));
    return id == null ? 0 : id;
  }

  public void addAttachment(long itemId, String key, int order) {
    jdbc.update(
        "INSERT INTO moderation_attachment (item_id, file_url, sort_order) VALUES (?, ?, ?)",
        itemId,
        key,
        order);
  }

  public List<MySupportReport> listMine(long userId) {
    return jdbc.query(
        """
        SELECT id, category, description, status, created_at, response_text, responded_at
        FROM moderation_item
        WHERE reporter_user_id = ? AND category IS NOT NULL
        ORDER BY created_at DESC, id DESC
        """,
        (rs, i) -> {
          Timestamp respondedAt = rs.getTimestamp("responded_at");
          return new MySupportReport(
              rs.getLong("id"),
              rs.getString("category"),
              rs.getString("description"),
              rs.getString("status"),
              rs.getTimestamp("created_at").toInstant(),
              rs.getString("response_text"),
              respondedAt == null ? null : respondedAt.toInstant());
        },
        userId);
  }

  /** Rỗng khi không có báo cáo hoặc báo cáo đã trả lời / đã đóng. */
  public Optional<AnsweredReport> answer(long itemId, String text, String admin, Instant now) {
    return jdbc
        .query(
            """
            UPDATE moderation_item
            SET status = 'RESPONDED', response_text = ?, responded_at = ?, responded_by = ?,
                handling_since = NULL, updated_at = ?, updated_by = ?
            WHERE id = ? AND (category IS NOT NULL OR queue = 'PHOTO_REMOVAL')
              AND status IN ('NEW', 'IN_PROGRESS')
            RETURNING reporter_user_id, reporter_email, category
            """,
            (rs, i) ->
                new AnsweredReport(
                    rs.getObject("reporter_user_id", Long.class),
                    rs.getString("reporter_email"),
                    rs.getString("category")),
            text,
            Timestamp.from(now),
            admin,
            Timestamp.from(now),
            admin,
            itemId)
        .stream()
        .findFirst();
  }

  /** Xóa ảnh đính kèm của mọi báo cáo do người dùng gửi, trả về khóa file cần xóa khỏi kho. */
  public List<String> deleteAttachments(long userId) {
    return jdbc.queryForList(
        """
        DELETE FROM moderation_attachment a USING moderation_item i
        WHERE a.item_id = i.id AND i.reporter_user_id = ?
        RETURNING a.file_url
        """,
        String.class,
        userId);
  }

  /** Giữ danh mục và nội dung, bỏ liên kết tới tài khoản và thông tin máy. */
  public void anonymize(long userId) {
    jdbc.update(
        """
        UPDATE moderation_item
        SET reporter_user_id = NULL, reporter_email = NULL, client_request_id = NULL,
            app_version = NULL, os_version = NULL, device_model = NULL
        WHERE reporter_user_id = ?
        """,
        userId);
  }
}
