package vn.gotogether.stamps.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.missions.api.StampIcon;
import vn.gotogether.shared.storage.FileStorage;

/** Huy hiệu và số liệu tem để xét huy hiệu (APP-26). */
@Repository
@RequiredArgsConstructor
public class BadgeRepository {

  private final JdbcTemplate jdbc;
  private final FileStorage storage;

  public record BadgeRow(
      long id,
      String code,
      String name,
      String description,
      String ruleType,
      int threshold,
      StampIcon icon) {}

  public record CityCount(long cityId, int stamps) {}

  /** Tuần đã có tem nhiều nhất của một mùa so với tổng số tuần của mùa đó. */
  public record SeasonCoverage(int coveredWeeks, int totalWeeks) {}

  public record StampTotals(int stamps, int rare, int hard) {}

  public List<BadgeRow> enabledBadges() {
    return badges("b.enabled");
  }

  /** ADM-20 BR-04: huy hiệu đã tắt vẫn hiện với người đã đạt. */
  public List<BadgeRow> visibleBadges(long userId) {
    return badges(
        "b.enabled OR EXISTS (SELECT 1 FROM user_badge u WHERE u.badge_id = b.id AND u.user_id = ?)",
        userId);
  }

  private List<BadgeRow> badges(String condition, Object... args) {
    return jdbc.query(
        "SELECT b.id, b.code, b.name, b.description, b.rule_type, b.rule_threshold,"
            + " i.icon_key, i.file_url"
            + " FROM badge b LEFT JOIN stamp_icon i ON i.id = b.stamp_icon_id"
            + " WHERE "
            + condition
            + " ORDER BY b.sort_order, b.id",
        (rs, i) ->
            new BadgeRow(
                rs.getLong("id"),
                rs.getString("code"),
                rs.getString("name"),
                rs.getString("description"),
                rs.getString("rule_type"),
                rs.getInt("rule_threshold"),
                icon(rs.getString("icon_key"), rs.getString("file_url"))),
        args);
  }

  private StampIcon icon(String key, String file) {
    return key == null
        ? null
        : new StampIcon(key, file == null ? null : storage.publicUrl(file).orElse(null));
  }

  public Map<Long, Instant> awarded(long userId) {
    return jdbc
        .query(
            "SELECT badge_id, awarded_at FROM user_badge WHERE user_id = ?",
            (rs, i) -> Map.entry(rs.getLong(1), rs.getTimestamp(2).toInstant()),
            userId)
        .stream()
        .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
  }

  /** Trao huy hiệu; trả {@code true} nếu là lần đầu (huy hiệu đã trao không bao giờ thu hồi). */
  public boolean award(long userId, long badgeId, Instant at) {
    return jdbc.update(
            "INSERT INTO user_badge (user_id, badge_id, awarded_at) VALUES (?, ?, ?)"
                + " ON CONFLICT DO NOTHING",
            userId,
            badgeId,
            Timestamp.from(at))
        > 0;
  }

  /** Tem còn hiệu lực, lượt bị hủy không tính (BR-08 của APP-22). */
  public StampTotals totals(long userId) {
    return jdbc.queryForObject(
        """
        SELECT count(*) AS stamps,
               count(*) FILTER (WHERE t.is_rare) AS rare,
               count(*) FILTER (WHERE c.difficulty = 'HARD') AS hard
        FROM stamp t JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
        WHERE t.user_id = ? AND t.status = 'ACTIVE'
        """,
        (rs, i) -> new StampTotals(rs.getInt("stamps"), rs.getInt("rare"), rs.getInt("hard")),
        userId);
  }

  public List<CityCount> cityCounts(long userId) {
    return jdbc.query(
        """
        SELECT t.city_id, count(*) AS n
        FROM stamp t JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
        WHERE t.user_id = ? AND t.status = 'ACTIVE'
        GROUP BY t.city_id ORDER BY n DESC, t.city_id
        """,
        (rs, i) -> new CityCount(rs.getLong("city_id"), rs.getInt("n")),
        userId);
  }

  /** Số tuần liên tiếp dài nhất có tem, tính trong từng mùa. */
  public int longestWeekStreak(long userId) {
    Integer n =
        jdbc.queryForObject(
            """
            SELECT COALESCE(max(n), 0) FROM (
              SELECT count(*) AS n FROM (
                SELECT season_id, week_no,
                       week_no - row_number() OVER (PARTITION BY season_id ORDER BY week_no) AS g
                FROM (SELECT DISTINCT t.season_id, w.week_no
                      FROM stamp t
                      JOIN season_week w ON w.id = t.season_week_id
                      JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
                      WHERE t.user_id = ? AND t.status = 'ACTIVE') d
              ) x GROUP BY season_id, g
            ) y
            """,
            Integer.class,
            userId);
    return n == null ? 0 : n;
  }

  /** Mùa người dùng phủ được nhiều tuần nhất (tính theo tỉ lệ); {@code null} khi chưa có tem. */
  public SeasonCoverage bestSeasonCoverage(long userId) {
    return jdbc
        .query(
            """
            SELECT count(DISTINCT t.season_week_id) AS covered,
                   (SELECT count(*) FROM season_week w WHERE w.season_id = t.season_id) AS total
            FROM stamp t JOIN mission_completion c ON c.id = t.completion_id AND c.status = 'VALID'
            WHERE t.user_id = ? AND t.status = 'ACTIVE'
            GROUP BY t.season_id
            ORDER BY count(DISTINCT t.season_week_id)::float
                     / GREATEST((SELECT count(*) FROM season_week w
                                  WHERE w.season_id = t.season_id), 1) DESC
            LIMIT 1
            """,
            (rs, i) -> new SeasonCoverage(rs.getInt("covered"), rs.getInt("total")),
            userId)
        .stream()
        .findFirst()
        .orElse(null);
  }
}
