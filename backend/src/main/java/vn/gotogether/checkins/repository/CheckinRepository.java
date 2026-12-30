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

  /** Ai gửi ảnh và lúc nào, để điền {Tên}, {giờ} của MSG-21-06. */
  public record CompletionInfo(String submitterName, Instant completedAt) {}

  /** Lượt hoàn thành còn hợp lệ của nhóm, nếu có (V-06, BR-08). */
  public Optional<CompletionInfo> completion(long scheduleId, long groupId) {
    return jdbc
        .query(
            """
            SELECT COALESCE(u.display_name, u.username) AS name, c.completed_at
            FROM mission_completion c
            JOIN app_user u ON u.id = c.submitted_by
            WHERE c.mission_schedule_id = ? AND c.group_id = ? AND c.status = 'VALID'
            LIMIT 1
            """,
            (rs, i) ->
                new CompletionInfo(
                    rs.getString("name"), rs.getTimestamp("completed_at").toInstant()),
            scheduleId,
            groupId)
        .stream()
        .findFirst();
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
      Instant submitDeadlineAt,
      int minFaces) {
    return jdbc.queryForObject(
        """
        INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id, checkin_at,
                                     latitude, longitude, accuracy_m, submit_deadline_at,
                                     min_faces)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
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
        Timestamp.from(submitDeadlineAt),
        minFaces);
  }

  public record AttemptRow(
      long id,
      long scheduleId,
      long missionId,
      long groupId,
      long userId,
      String status,
      Instant submitDeadlineAt,
      String difficulty,
      long cityId,
      long seasonId,
      long seasonWeekId,
      Instant weekEndAt,
      int minFaces) {}

  /** Khóa dòng lượt để hai lần gửi của cùng một lượt không chạy song song. */
  public Optional<AttemptRow> lockAttempt(long attemptId) {
    return jdbc
        .query(
            """
            SELECT a.id, a.mission_schedule_id, a.mission_id, a.group_id, a.user_id, a.status,
                   a.submit_deadline_at, m.difficulty, m.city_id, w.season_id, w.id AS week_id,
                   w.end_at, a.min_faces
            FROM mission_attempt a
            JOIN mission m ON m.id = a.mission_id
            JOIN mission_schedule ms ON ms.id = a.mission_schedule_id
            JOIN season_week w ON w.id = ms.season_week_id
            WHERE a.id = ?
            FOR UPDATE OF a
            """,
            (rs, i) ->
                new AttemptRow(
                    rs.getLong("id"),
                    rs.getLong("mission_schedule_id"),
                    rs.getLong("mission_id"),
                    rs.getLong("group_id"),
                    rs.getLong("user_id"),
                    rs.getString("status"),
                    rs.getTimestamp("submit_deadline_at").toInstant(),
                    rs.getString("difficulty"),
                    rs.getLong("city_id"),
                    rs.getLong("season_id"),
                    rs.getLong("week_id"),
                    rs.getTimestamp("end_at").toInstant(),
                    rs.getInt("min_faces")),
            attemptId)
        .stream()
        .findFirst();
  }

  /**
   * Ghi lượt hoàn thành. Trả rỗng khi nhóm đã có lượt khác (chỉ số duy nhất): dùng ON CONFLICT để
   * không làm hỏng giao dịch, còn đọc được người thắng cho MSG-21-06 (AT-01).
   */
  public Optional<Long> insertCompletion(
      AttemptRow a, Instant completedAt, int points, String photoKey, int faceCount) {
    return jdbc
        .query(
            """
            INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id, season_id,
                                            season_week_id, city_id, group_id, submitted_by,
                                            completed_at, difficulty, points, back_photo_url,
                                            face_count)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT DO NOTHING
            RETURNING id
            """,
            (rs, i) -> rs.getLong("id"),
            a.id(),
            a.scheduleId(),
            a.missionId(),
            a.seasonId(),
            a.seasonWeekId(),
            a.cityId(),
            a.groupId(),
            a.userId(),
            Timestamp.from(completedAt),
            a.difficulty(),
            points,
            photoKey,
            faceCount)
        .stream()
        .findFirst();
  }

  public String missionTitle(long missionId) {
    return jdbc.queryForObject("SELECT title FROM mission WHERE id = ?", String.class, missionId);
  }

  public void insertParticipants(long completionId, java.util.List<Long> userIds) {
    jdbc.batchUpdate(
        "INSERT INTO completion_participant (completion_id, user_id) VALUES (?, ?)",
        userIds,
        userIds.size(),
        (ps, userId) -> {
          ps.setLong(1, completionId);
          ps.setLong(2, userId);
        });
  }

  public void finishAttempt(long attemptId, String status, Instant at) {
    jdbc.update(
        "UPDATE mission_attempt SET status = ?, finished_at = ? WHERE id = ?",
        status,
        Timestamp.from(at),
        attemptId);
  }
}
