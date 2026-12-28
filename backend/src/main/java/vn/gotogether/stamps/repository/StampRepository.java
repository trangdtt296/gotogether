package vn.gotogether.stamps.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.missions.api.StampIcon;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.api.StampApi.Award;

/** Tem và lịch mùa cần cho hộ chiếu (APP-22). */
@Repository
@RequiredArgsConstructor
public class StampRepository {

  private final JdbcTemplate jdbc;
  private final FileStorage storage;

  public record SeasonRow(long id, String name) {}

  public record WeekRow(long id, int weekNo, Instant startAt, Instant endAt) {}

  /** {@code slot}: EASY, MEDIUM, HARD. {@code icon}: rỗng thì dùng hình theo độ khó. */
  public record StampRow(
      long weekId,
      String slot,
      long missionId,
      String missionTitle,
      Instant awardedAt,
      StampIcon icon) {}

  public record ScheduledRow(long weekId, String slot, long missionId) {}

  public void insert(Award a) {
    jdbc.batchUpdate(
        "INSERT INTO stamp (user_id, mission_id, completion_id, city_id, season_id,"
            + " season_week_id, group_name_snapshot, awarded_at)"
            + " VALUES (?, ?, ?, ?, ?, ?, ?, ?) ON CONFLICT DO NOTHING",
        a.userIds(),
        a.userIds().size(),
        (ps, userId) -> {
          ps.setLong(1, userId);
          ps.setLong(2, a.missionId());
          ps.setLong(3, a.completionId());
          ps.setLong(4, a.cityId());
          ps.setLong(5, a.seasonId());
          ps.setLong(6, a.seasonWeekId());
          ps.setString(7, a.groupName());
          ps.setTimestamp(8, Timestamp.from(a.awardedAt()));
        });
  }

  /** Trả về người có tem vừa bị gỡ. */
  public List<Long> revoke(long completionId) {
    return jdbc.queryForList(
        "UPDATE stamp SET status = 'REVOKED' WHERE completion_id = ? AND status = 'ACTIVE'"
            + " RETURNING user_id",
        Long.class,
        completionId);
  }

  /**
   * Bộ lọc mùa (A2): mùa người dùng có tem ở thành phố, cộng mùa đang diễn ra; mới nhất đứng đầu.
   */
  public List<SeasonRow> seasons(long userId, long cityId, Instant now) {
    return jdbc.query(
        """
        SELECT s.id, s.name FROM season s
        WHERE s.city_id = ? AND NOT s.deleted AND s.published_at IS NOT NULL
          AND (EXISTS (SELECT 1 FROM stamp t WHERE t.season_id = s.id AND t.user_id = ?
                         AND t.status = 'ACTIVE')
               OR s.id IN (SELECT w.season_id FROM season_week w
                            WHERE w.start_at <= ? AND ? < w.end_at + INTERVAL '1 second'))
        ORDER BY s.start_date DESC
        """,
        (rs, i) -> new SeasonRow(rs.getLong("id"), rs.getString("name")),
        cityId,
        userId,
        Timestamp.from(now),
        Timestamp.from(now));
  }

  /** Mùa đang diễn ra của thành phố (QĐ-77). */
  public Optional<Long> runningSeason(long cityId, Instant now) {
    return jdbc
        .queryForList(
            """
            SELECT s.id FROM season s JOIN season_week w ON w.season_id = s.id
            WHERE s.city_id = ? AND NOT s.deleted AND s.published_at IS NOT NULL
              AND w.start_at <= ? AND ? < w.end_at + INTERVAL '1 second'
            """,
            Long.class,
            cityId,
            Timestamp.from(now),
            Timestamp.from(now))
        .stream()
        .findFirst();
  }

  public List<WeekRow> weeks(long seasonId) {
    return jdbc.query(
        "SELECT id, week_no, start_at, end_at FROM season_week WHERE season_id = ? ORDER BY week_no",
        (rs, i) ->
            new WeekRow(
                rs.getLong("id"),
                rs.getInt("week_no"),
                rs.getTimestamp("start_at").toInstant(),
                rs.getTimestamp("end_at").toInstant()),
        seasonId);
  }

  /** Tem còn hiệu lực của người dùng trong mùa; lượt bị hủy không tính (BR-08). */
  public List<StampRow> stamps(long userId, long seasonId) {
    return jdbc.query(
        """
        SELECT t.season_week_id, c.difficulty, t.mission_id, m.title, t.awarded_at, i.icon_key,
               i.file_url
        FROM stamp t JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
        JOIN mission m ON m.id = t.mission_id
        LEFT JOIN stamp_icon i ON i.id = m.stamp_icon_id
        WHERE t.user_id = ? AND t.season_id = ? AND t.status = 'ACTIVE' AND NOT t.is_rare
        ORDER BY t.awarded_at
        """,
        (rs, i) ->
            new StampRow(
                rs.getLong("season_week_id"),
                rs.getString("difficulty"),
                rs.getLong("mission_id"),
                rs.getString("title"),
                rs.getTimestamp("awarded_at").toInstant(),
                icon(rs)),
        userId,
        seasonId);
  }

  /** Nhiệm vụ đã xếp của một tuần, để ô trống tuần này mở APP-09 (AC-04). */
  public List<ScheduledRow> scheduled(long seasonWeekId) {
    return jdbc.query(
        "SELECT season_week_id, slot, mission_id FROM mission_schedule"
            + " WHERE season_week_id = ? AND slot <> 'SECRET'",
        (rs, i) ->
            new ScheduledRow(
                rs.getLong("season_week_id"), rs.getString("slot"), rs.getLong("mission_id")),
        seasonWeekId);
  }

  public record DetailRow(
      long missionId,
      long cityId,
      String difficulty,
      int points,
      int weekNo,
      String missionTitle,
      String place,
      String cityName,
      Instant completedAt,
      long groupId,
      String groupName,
      String photoKey,
      boolean photoHidden,
      StampIcon icon) {}

  /** BR-01: chỉ tem còn hiệu lực trong hộ chiếu của chính người dùng. */
  public Optional<DetailRow> detail(long userId, long missionId) {
    return jdbc
        .query(
            """
            SELECT t.mission_id, t.city_id, c.difficulty, c.points, w.week_no, m.title, m.address,
                   ci.name AS city_name, c.completed_at, c.group_id, t.group_name_snapshot,
                   c.back_photo_url, c.photo_hidden, i.icon_key, i.file_url
            FROM stamp t
            JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
            JOIN mission m ON m.id = t.mission_id
            LEFT JOIN stamp_icon i ON i.id = m.stamp_icon_id
            JOIN city ci ON ci.id = t.city_id
            JOIN season_week w ON w.id = t.season_week_id
            WHERE t.user_id = ? AND t.mission_id = ? AND t.status = 'ACTIVE'
            """,
            (rs, i) ->
                new DetailRow(
                    rs.getLong("mission_id"),
                    rs.getLong("city_id"),
                    rs.getString("difficulty"),
                    rs.getInt("points"),
                    rs.getInt("week_no"),
                    rs.getString("title"),
                    rs.getString("address"),
                    rs.getString("city_name"),
                    rs.getTimestamp("completed_at").toInstant(),
                    rs.getLong("group_id"),
                    rs.getString("group_name_snapshot"),
                    rs.getString("back_photo_url"),
                    rs.getBoolean("photo_hidden"),
                    icon(rs)),
            userId,
            missionId)
        .stream()
        .findFirst();
  }

  /** AC-03: nhiệm vụ của các tem trong hộ chiếu thành phố, theo thứ tự đạt. */
  public List<Long> missionIds(long userId, long cityId) {
    return jdbc.queryForList(
        """
        SELECT t.mission_id
        FROM stamp t JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
        WHERE t.user_id = ? AND t.city_id = ? AND t.status = 'ACTIVE'
        ORDER BY t.awarded_at, t.id
        """,
        Long.class,
        userId,
        cityId);
  }

  /** ADM-20 BR-07: hình đã tắt vẫn trả cho tem đã nhận. */
  private StampIcon icon(ResultSet rs) throws SQLException {
    String key = rs.getString("icon_key");
    String file = rs.getString("file_url");
    return key == null
        ? null
        : new StampIcon(key, file == null ? null : storage.publicUrl(file).orElse(null));
  }

  public record CityTotal(int stamps, int seasons) {}

  /** APP-45 STT 1: tổng tem và số mùa đã có tem ở thành phố. */
  public CityTotal cityTotal(long userId, long cityId) {
    return jdbc.queryForObject(
        """
        SELECT COUNT(*) AS stamps, COUNT(DISTINCT t.season_id) AS seasons
        FROM stamp t JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
        WHERE t.user_id = ? AND t.city_id = ? AND t.status = 'ACTIVE' AND NOT t.is_rare
        """,
        (rs, i) -> new CityTotal(rs.getInt("stamps"), rs.getInt("seasons")),
        userId,
        cityId);
  }
}
