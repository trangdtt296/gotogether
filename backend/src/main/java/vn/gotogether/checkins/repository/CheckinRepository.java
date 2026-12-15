package vn.gotogether.checkins.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Truy vấn cho check-in (APP-17). */
@Repository
@RequiredArgsConstructor
public class CheckinRepository {

  private final JdbcTemplate jdbc;

  public record Target(
      long scheduleId,
      long cityId,
      String missionType,
      Double latitude,
      Double longitude,
      Integer radiusM,
      Instant weekStartAt,
      Instant weekEndAt) {}

  /** Nhiệm vụ đang phát hành ở tuần đã bắt đầu, lần phát hành gần nhất (V-05). */
  public Optional<Target> findTarget(long missionId, Instant now) {
    return jdbc
        .query(
            """
            SELECT ms.id AS schedule_id, m.city_id, m.mission_type, m.latitude, m.longitude,
                   m.radius_m, w.start_at, w.end_at
            FROM mission m
            JOIN mission_schedule ms ON ms.mission_id = m.id AND ms.slot <> 'SECRET'
            JOIN season_week w ON w.id = ms.season_week_id AND w.start_at <= ?
            JOIN season s ON s.id = w.season_id AND NOT s.deleted AND s.published_at IS NOT NULL
            WHERE m.id = ? AND NOT m.deleted
            ORDER BY w.start_at DESC
            LIMIT 1
            """,
            (rs, i) ->
                new Target(
                    rs.getLong("schedule_id"),
                    rs.getLong("city_id"),
                    rs.getString("mission_type"),
                    rs.getObject("latitude") == null ? null : rs.getDouble("latitude"),
                    rs.getObject("longitude") == null ? null : rs.getDouble("longitude"),
                    rs.getObject("radius_m") == null ? null : rs.getInt("radius_m"),
                    rs.getTimestamp("start_at").toInstant(),
                    rs.getTimestamp("end_at").toInstant()),
            Timestamp.from(now),
            missionId)
        .stream()
        .findFirst();
  }

  /** Nhóm đã có lượt hoàn thành còn hợp lệ (V-06, BR-08). */
  public boolean completed(long scheduleId, long groupId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM mission_completion"
                + " WHERE mission_schedule_id = ? AND group_id = ? AND status = 'VALID')",
            Boolean.class,
            scheduleId,
            groupId));
  }

  public long insertAttempt(
      long scheduleId,
      long missionId,
      long groupId,
      long userId,
      Instant checkinAt,
      double latitude,
      double longitude,
      double accuracyM,
      Instant submitDeadlineAt) {
    return jdbc.queryForObject(
        """
        INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id, checkin_at,
                                     latitude, longitude, accuracy_m, submit_deadline_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
        """,
        Long.class,
        scheduleId,
        missionId,
        groupId,
        userId,
        Timestamp.from(checkinAt),
        latitude,
        longitude,
        accuracyM,
        Timestamp.from(submitDeadlineAt));
  }
}
