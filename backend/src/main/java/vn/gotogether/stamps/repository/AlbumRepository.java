package vn.gotogether.stamps.repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Ảnh kép của nhóm cho Album (APP-24). */
@Repository
@RequiredArgsConstructor
public class AlbumRepository {

  private final JdbcTemplate jdbc;

  public record SeasonRow(long id, String name) {}

  public record PhotoRow(
      long completionId,
      long missionId,
      String difficulty,
      int weekNo,
      Instant completedAt,
      boolean hasStamp) {}

  /**
   * Mùa của thành phố mà nhóm có ảnh, cộng mùa đang diễn ra; mới nhất đứng đầu. Ảnh bị ẩn không
   * tính (BR-01).
   */
  public List<SeasonRow> seasons(long groupId, long cityId, Long runningSeasonId) {
    return jdbc.query(
        """
        SELECT s.id, s.name FROM season s
        WHERE s.city_id = ? AND NOT s.deleted AND s.published_at IS NOT NULL
          AND (s.id = ?
               OR EXISTS (SELECT 1 FROM mission_completion c
                           WHERE c.season_id = s.id AND c.group_id = ?
                             AND c.status = 'VALID' AND NOT c.photo_hidden))
        ORDER BY s.start_date DESC
        """,
        (rs, i) -> new SeasonRow(rs.getLong("id"), rs.getString("name")),
        cityId,
        runningSeasonId == null ? -1L : runningSeasonId,
        groupId);
  }

  /** BR-01, BR-02: lượt hoàn thành còn hiệu lực, ảnh không bị ẩn; tuần mới nhất trước. */
  public List<PhotoRow> photos(long userId, long groupId, long seasonId) {
    return jdbc.query(
        """
        SELECT c.id, c.mission_id, c.difficulty, c.completed_at, w.week_no,
               EXISTS (SELECT 1 FROM stamp t
                        WHERE t.user_id = ? AND t.mission_id = c.mission_id
                          AND t.status = 'ACTIVE') AS has_stamp
        FROM mission_completion c JOIN season_week w ON w.id = c.season_week_id
        WHERE c.group_id = ? AND c.season_id = ? AND c.status = 'VALID' AND NOT c.photo_hidden
        ORDER BY w.week_no DESC, c.completed_at, c.id
        """,
        (rs, i) ->
            new PhotoRow(
                rs.getLong("id"),
                rs.getLong("mission_id"),
                rs.getString("difficulty"),
                rs.getInt("week_no"),
                rs.getTimestamp("completed_at").toInstant(),
                rs.getBoolean("has_stamp")),
        userId,
        groupId,
        seasonId);
  }

  /** Khóa ảnh của một lượt hoàn thành thuộc nhóm; rỗng nếu không có, đã hủy hoặc bị ẩn. */
  public Optional<String> photoKey(long groupId, long completionId) {
    return jdbc
        .queryForList(
            """
            SELECT back_photo_url FROM mission_completion
            WHERE id = ? AND group_id = ? AND status = 'VALID' AND NOT photo_hidden
            """,
            String.class,
            completionId,
            groupId)
        .stream()
        .findFirst();
  }
}
