package vn.gotogether.missions.repository;

import java.sql.Timestamp;
import java.text.Normalizer;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import vn.gotogether.missions.dto.response.ScheduleCandidateResponse;
import vn.gotogether.missions.dto.response.ScheduleSeasonResponse;

/** Truy vấn Lịch nhiệm vụ (ADM-05): bảng {@code mission_schedule}, {@code season_week}. */
@Repository
@RequiredArgsConstructor
public class MissionScheduleRepository {

  private final JdbcClient jdbc;

  public record WeekRow(long id, int weekNo, Instant startAt, Instant endAt) {}

  /** Một ô đã xếp. */
  public record SlotRow(
      long weekId, String slot, long missionId, String code, String title, String difficulty) {}

  /** Nhiệm vụ được kéo vào ô, để kiểm tra V-01. */
  public record MissionRow(
      long id, String code, String title, long cityId, String difficulty, String status) {}

  /** Mùa mới nhất lên đầu. Trạng thái suy từ giờ của các tuần (QĐ-75). */
  public List<ScheduleSeasonResponse> seasons(Instant now) {
    return jdbc.sql(
            """
            SELECT s.id, s.city_id, s.name, s.start_date, s.end_date, COUNT(w.id) AS weeks,
                   CASE
                     WHEN s.finalized_at IS NOT NULL THEN 'FINALIZED'
                     WHEN s.published_at IS NULL THEN 'DRAFT'
                     WHEN :now < MIN(w.start_at) THEN 'UPCOMING'
                     WHEN :now <= MAX(w.end_at) THEN 'RUNNING'
                     ELSE 'ENDED'
                   END AS status
            FROM season s
            JOIN season_week w ON w.season_id = s.id
            WHERE s.deleted = FALSE
            GROUP BY s.id
            ORDER BY s.start_date DESC
            """)
        .param("now", Timestamp.from(now))
        .query(
            (rs, row) ->
                new ScheduleSeasonResponse(
                    rs.getLong("id"),
                    rs.getLong("city_id"),
                    rs.getString("name"),
                    rs.getDate("start_date").toLocalDate(),
                    rs.getDate("end_date").toLocalDate(),
                    rs.getInt("weeks"),
                    rs.getString("status")))
        .list();
  }

  /** QĐ-77: mùa phải thuộc đúng thành phố đang xếp lịch. */
  public boolean seasonExists(long seasonId, long cityId) {
    return jdbc.sql(
            "SELECT EXISTS (SELECT 1 FROM season"
                + " WHERE id = :id AND city_id = :city AND deleted = FALSE)")
        .param("id", seasonId)
        .param("city", cityId)
        .query(Boolean.class)
        .single();
  }

  /** Mùa còn Nháp: chưa tuần nào phát hành nên xếp, đổi, gỡ tự do. */
  public boolean isDraft(long seasonId) {
    return jdbc.sql("SELECT published_at IS NULL FROM season WHERE id = :id")
        .param("id", seasonId)
        .query(Boolean.class)
        .single();
  }

  /** Khóa chung để hai lần lưu cùng lúc (kể cả ở hai mùa) không làm hỏng BR-04. */
  public void lockSchedule() {
    jdbc.sql("SELECT pg_advisory_xact_lock(hashtext('mission_schedule'))").query().singleRow();
  }

  /** BR-04: các nhiệm vụ (trong danh sách) đã nằm ở mùa khác. */
  public List<Long> missionsInOtherSeasons(long seasonId, List<Long> missionIds) {
    if (missionIds.isEmpty()) {
      return List.of();
    }
    return jdbc.sql(
            "SELECT DISTINCT mission_id FROM mission_schedule"
                + " WHERE season_id <> :seasonId AND mission_id IN (:ids)")
        .param("seasonId", seasonId)
        .param("ids", missionIds)
        .query(Long.class)
        .list();
  }

  public List<WeekRow> weeks(long seasonId) {
    return jdbc.sql(
            "SELECT id, week_no, start_at, end_at FROM season_week WHERE season_id = :id"
                + " ORDER BY week_no")
        .param("id", seasonId)
        .query(
            (rs, row) ->
                new WeekRow(
                    rs.getLong("id"),
                    rs.getInt("week_no"),
                    rs.getTimestamp("start_at").toInstant(),
                    rs.getTimestamp("end_at").toInstant()))
        .list();
  }

  public List<SlotRow> slots(long seasonId, long cityId) {
    return jdbc.sql(
            """
            SELECT ms.season_week_id, ms.slot, m.id, m.code, m.title, m.difficulty
            FROM mission_schedule ms
            JOIN mission m ON m.id = ms.mission_id
            WHERE ms.season_id = :seasonId AND ms.city_id = :cityId
            """)
        .param("seasonId", seasonId)
        .param("cityId", cityId)
        .query(
            (rs, row) ->
                new SlotRow(
                    rs.getLong("season_week_id"),
                    rs.getString("slot"),
                    rs.getLong("id"),
                    rs.getString("code"),
                    rs.getString("title"),
                    rs.getString("difficulty")))
        .list();
  }

  /**
   * Nhiệm vụ Sẵn sàng của thành phố; bỏ nhiệm vụ đã xếp ở mùa khác, kèm tuần đã xếp trong mùa
   * (BR-04).
   */
  public List<ScheduleCandidateResponse> candidates(
      long seasonId, long cityId, String keyword, String difficulty) {
    String sql =
        """
        SELECT m.id, m.code, m.title, m.address, m.difficulty, w.week_no
        FROM mission m
        LEFT JOIN mission_schedule ms ON ms.mission_id = m.id
        LEFT JOIN season_week w ON w.id = ms.season_week_id
        WHERE m.deleted = FALSE AND m.status = 'READY' AND m.city_id = :cityId
          AND (ms.season_id IS NULL OR ms.season_id = :seasonId)
          AND (CAST(:keyword AS TEXT) IS NULL
               OR unaccent(m.title) ILIKE unaccent(:keyword) ESCAPE '\\'
               OR unaccent(m.code) ILIKE unaccent(:keyword) ESCAPE '\\')
          AND (CAST(:difficulty AS TEXT) IS NULL OR m.difficulty = :difficulty)
        ORDER BY m.code
        """;
    return jdbc.sql(sql)
        .param("seasonId", seasonId)
        .param("cityId", cityId)
        .param("keyword", keyword == null ? null : like(keyword))
        .param("difficulty", difficulty)
        .query(
            (rs, row) ->
                new ScheduleCandidateResponse(
                    rs.getLong("id"),
                    rs.getString("code"),
                    rs.getString("title"),
                    rs.getString("address"),
                    rs.getString("difficulty"),
                    0,
                    (Integer) rs.getObject("week_no")))
        .list();
  }

  public Optional<MissionRow> mission(long id) {
    return jdbc.sql(
            "SELECT id, code, title, city_id, difficulty, status FROM mission"
                + " WHERE id = :id AND deleted = FALSE")
        .param("id", id)
        .query(
            (rs, row) ->
                new MissionRow(
                    rs.getLong("id"),
                    rs.getString("code"),
                    rs.getString("title"),
                    rs.getLong("city_id"),
                    rs.getString("difficulty"),
                    rs.getString("status")))
        .optional();
  }

  public void deleteSlot(long weekId, long cityId, String slot) {
    jdbc.sql(
            "DELETE FROM mission_schedule WHERE season_week_id = :weekId AND city_id = :cityId"
                + " AND slot = :slot")
        .param("weekId", weekId)
        .param("cityId", cityId)
        .param("slot", slot)
        .update();
  }

  public void insertSlot(
      long seasonId,
      long weekId,
      long cityId,
      String slot,
      long missionId,
      String actorId,
      Instant now) {
    jdbc.sql(
            """
            INSERT INTO mission_schedule
                (season_id, season_week_id, city_id, slot, mission_id, created_at, created_by)
            VALUES (:seasonId, :weekId, :cityId, :slot, :missionId, :now, :actorId)
            """)
        .param("seasonId", seasonId)
        .param("weekId", weekId)
        .param("cityId", cityId)
        .param("slot", slot)
        .param("missionId", missionId)
        .param("now", Timestamp.from(now))
        .param("actorId", actorId)
        .update();
  }

  private static String like(String keyword) {
    // NFC để chữ có dấu dạng tổ hợp và dạng rời đều khớp; unaccent ở SQL lo phần dấu và hoa thường
    String text = Normalizer.normalize(keyword, Normalizer.Form.NFC);
    return "%" + text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
  }
}
