package vn.gotogether.checkins.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Ẩn ảnh và hủy lượt hoàn thành (ADM-15). */
@Repository
@RequiredArgsConstructor
public class CompletionModerationRepository {

  private final JdbcTemplate jdbc;

  public record CompletionRow(
      String status, long cityId, String missionTitle, boolean seasonFinalized) {}

  /**
   * Khóa mùa (chia sẻ) rồi khóa lượt: chốt mùa khóa dòng mùa để ghi bảng, nên hai việc không chạy
   * chồng nhau.
   */
  public Optional<CompletionRow> lock(long completionId) {
    jdbc.queryForList(
        """
        SELECT s.id FROM season s
        WHERE s.id = (SELECT season_id FROM mission_completion WHERE id = ?) FOR SHARE
        """,
        completionId);
    return jdbc
        .query(
            """
            SELECT c.status, c.city_id, m.title, s.finalized_at IS NOT NULL AS finalized
            FROM mission_completion c
            JOIN mission m ON m.id = c.mission_id
            JOIN season s ON s.id = c.season_id
            WHERE c.id = ? FOR UPDATE OF c
            """,
            (rs, i) ->
                new CompletionRow(
                    rs.getString("status"),
                    rs.getLong("city_id"),
                    rs.getString("title"),
                    rs.getBoolean("finalized")),
            completionId)
        .stream()
        .findFirst();
  }

  /** {@code false} khi không có lượt hoặc ảnh đã ẩn. */
  public boolean hidePhoto(long completionId) {
    return jdbc.update(
            "UPDATE mission_completion SET photo_hidden = TRUE WHERE id = ? AND NOT photo_hidden",
            completionId)
        > 0;
  }

  public void cancel(long completionId, String adminId, String reason, Instant now) {
    jdbc.update(
        """
        UPDATE mission_completion
        SET status = 'CANCELLED', cancelled_at = ?, cancelled_by = ?, cancel_reason = ?
        WHERE id = ?
        """,
        Timestamp.from(now),
        adminId,
        reason,
        completionId);
  }
}
