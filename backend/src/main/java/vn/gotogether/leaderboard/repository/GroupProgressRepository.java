package vn.gotogether.leaderboard.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** Số liệu của mùa đang chạy, tính từ {@code mission_completion} (chỉ lượt còn hợp lệ). */
@Repository
@RequiredArgsConstructor
public class GroupProgressRepository {

  private final NamedParameterJdbcTemplate jdbc;

  public record CurrentWeek(long seasonId, long seasonWeekId) {}

  public record Standing(int points, int rank) {}

  /** Tuần chơi chứa {@code now} theo mùa của thành phố từng nhóm; ngoài mùa thì không có mục. */
  public Map<Long, CurrentWeek> currentWeeks(Instant now, List<Long> groupIds) {
    Map<Long, CurrentWeek> result = new HashMap<>();
    jdbc.query(
        """
        SELECT g.id, w.season_id, w.id FROM player_group g
        JOIN season s ON s.city_id = g.city_id AND NOT s.deleted AND s.published_at IS NOT NULL AND s.cancelled_at IS NULL
        JOIN season_week w ON w.season_id = s.id
        WHERE g.id IN (:ids)
          AND w.start_at <= :now AND :now < w.end_at + INTERVAL '1 second'
        """,
        Map.of("now", Timestamp.from(now), "ids", groupIds),
        rs -> {
          result.put(rs.getLong(1), new CurrentWeek(rs.getLong(2), rs.getLong(3)));
        });
    return result;
  }

  public Map<Long, Integer> weekCompletedCounts(List<Long> seasonWeekIds, List<Long> groupIds) {
    Map<Long, Integer> result = new HashMap<>();
    jdbc.query(
        """
        SELECT group_id, COUNT(*) FROM mission_completion
        WHERE season_week_id IN (:weeks) AND status = 'VALID' AND group_id IN (:ids)
        GROUP BY group_id
        """,
        Map.of("weeks", seasonWeekIds, "ids", groupIds),
        rs -> {
          result.put(rs.getLong(1), rs.getInt(2));
        });
    return result;
  }

  /**
   * Điểm và hạng theo thành phố (APP-27 BR-04, QĐ-59): điểm cao hơn → đạt số điểm đó sớm hơn →
   * nhiều nhiệm vụ Khó hơn → nhóm tạo sớm hơn. Nhóm giải tán không nằm trong bảng đang chạy
   * (BR-10).
   */
  public Map<Long, Standing> standings(List<Long> seasonIds, List<Long> groupIds) {
    Map<Long, Standing> result = new HashMap<>();
    jdbc.query(
        """
        SELECT ranked.group_id, ranked.points, ranked.rank_no
        FROM (
            SELECT t.group_id, t.points,
                   ROW_NUMBER() OVER (
                       PARTITION BY t.city_id
                       ORDER BY t.points DESC, t.reached_at, t.hard_count DESC, t.created_at,
                                t.group_id) AS rank_no
            FROM (
                SELECT c.city_id, g.id AS group_id, g.created_at,
                       SUM(c.points) AS points,
                       MAX(c.completed_at) AS reached_at,
                       COUNT(*) FILTER (WHERE c.difficulty = 'HARD') AS hard_count
                FROM mission_completion c
                JOIN player_group g ON g.id = c.group_id
                WHERE c.season_id IN (:seasons) AND c.status = 'VALID'
                  AND g.status = 'ACTIVE' AND NOT g.deleted
                  AND c.city_id IN (SELECT city_id FROM player_group WHERE id IN (:ids))
                GROUP BY c.city_id, g.id, g.created_at
            ) t
        ) ranked
        WHERE ranked.group_id IN (:ids)
        """,
        Map.of("seasons", seasonIds, "ids", groupIds),
        rs -> {
          result.put(rs.getLong(1), new Standing(rs.getInt(2), rs.getInt(3)));
        });
    return result;
  }

  public Map<Long, Instant> lastCompletedAt(List<Long> groupIds) {
    Map<Long, Instant> result = new HashMap<>();
    jdbc.query(
        """
        SELECT group_id, MAX(completed_at) FROM mission_completion
        WHERE status = 'VALID' AND group_id IN (:ids)
        GROUP BY group_id
        """,
        Map.of("ids", groupIds),
        rs -> {
          result.put(rs.getLong(1), rs.getTimestamp(2).toInstant());
        });
    return result;
  }
}
