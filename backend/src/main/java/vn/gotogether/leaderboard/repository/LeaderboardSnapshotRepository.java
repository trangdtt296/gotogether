package vn.gotogether.leaderboard.repository;

import java.sql.Timestamp;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Bảng {@code leaderboard_snapshot}: bảng xếp hạng đã chốt. */
@Repository
@RequiredArgsConstructor
public class LeaderboardSnapshotRepository {

  private final JdbcTemplate jdbc;

  /**
   * APP-27 BR-04 (QĐ-59): điểm cao hơn → đạt số điểm đó sớm hơn → nhiều nhiệm vụ Khó hơn → nhóm tạo
   * sớm hơn. Chỉ tính lượt còn hợp lệ.
   */
  public int insertSnapshot(long seasonId, Instant seasonEnd, Instant finalizedAt) {
    return jdbc.update(
        """
        INSERT INTO leaderboard_snapshot
            (season_id, city_id, group_id, group_name, rank_no, points, points_reached_at,
             hard_count, group_created_at, completion_count, finalized_at)
        SELECT ?, t.city_id, t.group_id, t.name,
               ROW_NUMBER() OVER (
                   PARTITION BY t.city_id
                   ORDER BY t.points DESC, t.reached_at, t.hard_count DESC, t.created_at,
                            t.group_id),
               t.points, t.reached_at, t.hard_count, t.created_at, t.completion_count, ?
        FROM (
            SELECT c.city_id, g.id AS group_id, g.name, g.created_at,
                   SUM(c.points) AS points,
                   MAX(c.completed_at) AS reached_at,
                   COUNT(*) FILTER (WHERE c.difficulty = 'HARD') AS hard_count,
                   COUNT(*) AS completion_count
            FROM mission_completion c
            JOIN player_group g ON g.id = c.group_id
            WHERE c.season_id = ?
              AND c.status = 'VALID'
              AND (g.dissolved_at IS NULL OR g.dissolved_at >= ?)
            GROUP BY c.city_id, g.id, g.name, g.created_at
        ) t
        """,
        seasonId,
        Timestamp.from(finalizedAt),
        seasonId,
        Timestamp.from(seasonEnd));
  }
}
