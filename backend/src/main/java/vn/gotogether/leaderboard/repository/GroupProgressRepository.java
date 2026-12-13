package vn.gotogether.leaderboard.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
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

  /** Tuần chơi chứa {@code now} (QĐ-75); rỗng khi đang ngoài mùa. */
  public Optional<CurrentWeek> currentWeek(Instant now) {
    return jdbc
        .query(
            """
            SELECT w.season_id, w.id FROM season_week w
            JOIN season s ON s.id = w.season_id AND NOT s.deleted
            WHERE w.start_at <= :now AND :now < w.end_at + INTERVAL '1 second'
            """,
            Map.of("now", Timestamp.from(now)),
            (rs, i) -> new CurrentWeek(rs.getLong(1), rs.getLong(2)))
        .stream()
        .findFirst();
  }

  public Map<Long, Integer> weekCompletedCounts(long seasonWeekId, List<Long> groupIds) {
    Map<Long, Integer> result = new HashMap<>();
    jdbc.query(
        """
        SELECT group_id, COUNT(*) FROM mission_completion
        WHERE season_week_id = :week AND status = 'VALID' AND group_id IN (:ids)
        GROUP BY group_id
        """,
        Map.of("week", seasonWeekId, "ids", groupIds),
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
  public Map<Long, Standing> standings(long seasonId, List<Long> groupIds) {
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
                WHERE c.season_id = :season AND c.status = 'VALID'
                  AND g.status = 'ACTIVE' AND NOT g.deleted
                  AND c.city_id IN (SELECT city_id FROM player_group WHERE id IN (:ids))
                GROUP BY c.city_id, g.id, g.created_at
            ) t
        ) ranked
        WHERE ranked.group_id IN (:ids)
        """,
        Map.of("season", seasonId, "ids", groupIds),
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
