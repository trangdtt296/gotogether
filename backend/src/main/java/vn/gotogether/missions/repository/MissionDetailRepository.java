package vn.gotogether.missions.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Truy vấn đọc cho chi tiết nhiệm vụ (APP-09). */
@Repository
@RequiredArgsConstructor
public class MissionDetailRepository {

  private final JdbcTemplate jdbc;

  public record Detail(
      long cityId,
      long scheduleId,
      String title,
      String description,
      String difficulty,
      String missionType,
      String address,
      Double latitude,
      Double longitude,
      Integer radiusM,
      Instant weekEndAt,
      Long proposerId,
      Long stampIconId) {}

  /**
   * Nhiệm vụ chưa bị gỡ, kèm lần phát hành gần nhất (V-01, V-02). Tuần chưa bắt đầu không trả để
   * không lộ nhiệm vụ sắp tới.
   */
  public Optional<Detail> find(long missionId, Instant now) {
    return jdbc
        .query(
            """
            SELECT m.city_id, ms.id AS schedule_id, m.title, m.description, m.difficulty,
                   m.mission_type, m.address, m.latitude, m.longitude, m.radius_m, w.end_at,
                   p.user_id AS proposer_id, m.stamp_icon_id
            FROM mission m
            JOIN mission_schedule ms ON ms.mission_id = m.id AND ms.slot <> 'SECRET'
            JOIN season_week w ON w.id = ms.season_week_id AND w.start_at <= ?
            JOIN season s ON s.id = w.season_id AND NOT s.deleted AND s.published_at IS NOT NULL
            LEFT JOIN mission_proposal p ON p.id = m.proposal_id AND m.show_proposer_name
            WHERE m.id = ? AND NOT m.deleted
            ORDER BY w.start_at DESC
            LIMIT 1
            """,
            (rs, i) ->
                new Detail(
                    rs.getLong("city_id"),
                    rs.getLong("schedule_id"),
                    rs.getString("title"),
                    rs.getString("description"),
                    rs.getString("difficulty"),
                    rs.getString("mission_type"),
                    rs.getString("address"),
                    rs.getObject("latitude") == null ? null : rs.getDouble("latitude"),
                    rs.getObject("longitude") == null ? null : rs.getDouble("longitude"),
                    rs.getObject("radius_m") == null ? null : rs.getInt("radius_m"),
                    rs.getTimestamp("end_at").toInstant(),
                    rs.getObject("proposer_id") == null ? null : rs.getLong("proposer_id"),
                    rs.getObject("stamp_icon_id") == null ? null : rs.getLong("stamp_icon_id")),
            Timestamp.from(now),
            missionId)
        .stream()
        .findFirst();
  }

  /** Lúc nhóm hoàn thành lượt còn hợp lệ của nhiệm vụ (BR-06). */
  public Optional<Instant> completedAt(long scheduleId, long groupId) {
    return jdbc
        .query(
            """
            SELECT completed_at FROM mission_completion
            WHERE mission_schedule_id = ? AND group_id = ? AND status = 'VALID'
            LIMIT 1
            """,
            (rs, i) -> rs.getTimestamp(1).toInstant(),
            scheduleId,
            groupId)
        .stream()
        .findFirst();
  }
}
