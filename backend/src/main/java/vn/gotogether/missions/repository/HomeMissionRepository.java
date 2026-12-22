package vn.gotogether.missions.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Truy vấn đọc nhiệm vụ tuần cho Trang chủ (APP-07). */
@Repository
@RequiredArgsConstructor
public class HomeMissionRepository {

  private final JdbcTemplate jdbc;

  public record Week(long id, Instant startAt, Instant endAt) {}

  public record Row(
      long missionId,
      long scheduleId,
      String slot,
      String title,
      String missionType,
      String address) {}

  /** Tuần chơi chứa {@code now} của mùa thành phố (QĐ-75, QĐ-77); rỗng khi thành phố ngoài mùa. */
  public Optional<Week> currentWeek(long cityId, Instant now) {
    Timestamp at = Timestamp.from(now);
    return jdbc
        .query(
            """
            SELECT w.id, w.start_at, w.end_at FROM season_week w
            JOIN season s ON s.id = w.season_id AND NOT s.deleted AND s.city_id = ?
                AND s.published_at IS NOT NULL
            WHERE w.start_at <= ? AND ? < w.end_at + INTERVAL '1 second'
            """,
            (rs, i) ->
                new Week(
                    rs.getLong("id"),
                    rs.getTimestamp("start_at").toInstant(),
                    rs.getTimestamp("end_at").toInstant()),
            cityId,
            at,
            at)
        .stream()
        .findFirst();
  }

  /**
   * Giờ bắt đầu tuần chơi kế tiếp sau {@code now} của mùa đã công bố ở thành phố (APP-39 BR-03,
   * QĐ-82), kể cả tuần đầu của mùa sau; rỗng khi chưa có tuần nào sau (AT-21).
   */
  public Optional<Instant> nextWeekStart(long cityId, Instant now) {
    return jdbc
        .query(
            """
            SELECT MIN(w.start_at) AS start_at FROM season_week w
            JOIN season s ON s.id = w.season_id AND NOT s.deleted AND s.city_id = ?
                AND s.published_at IS NOT NULL
            WHERE w.start_at > ?
            """,
            (rs, i) -> rs.getTimestamp("start_at"),
            cityId,
            Timestamp.from(now))
        .stream()
        .filter(java.util.Objects::nonNull)
        .map(Timestamp::toInstant)
        .findFirst();
  }

  /** Nhiệm vụ đã xếp theo thứ tự Dễ, Vừa, Khó (BR-02); không lấy nhiệm vụ bí mật (BR-13). */
  public List<Row> scheduled(long seasonWeekId, long cityId) {
    return jdbc.query(
        """
        SELECT ms.id AS schedule_id, ms.slot, m.id AS mission_id, m.title, m.mission_type,
               m.address
        FROM mission_schedule ms
        JOIN mission m ON m.id = ms.mission_id
        WHERE ms.season_week_id = ? AND ms.city_id = ? AND ms.slot <> 'SECRET'
        ORDER BY CASE ms.slot WHEN 'EASY' THEN 1 WHEN 'MEDIUM' THEN 2 ELSE 3 END
        """,
        (rs, i) ->
            new Row(
                rs.getLong("mission_id"),
                rs.getLong("schedule_id"),
                rs.getString("slot"),
                rs.getString("title"),
                rs.getString("mission_type"),
                rs.getString("address")),
        seasonWeekId,
        cityId);
  }

  /** Lượt hoàn thành còn hợp lệ của nhóm trong tuần: id lịch nhiệm vụ và điểm (BR-05). */
  public List<Completion> completions(long seasonWeekId, long groupId) {
    return jdbc.query(
        """
        SELECT mission_schedule_id, points FROM mission_completion
        WHERE season_week_id = ? AND group_id = ? AND status = 'VALID'
        """,
        (rs, i) -> new Completion(rs.getLong(1), rs.getInt(2)),
        seasonWeekId,
        groupId);
  }

  public record Completion(long scheduleId, int points) {}
}
