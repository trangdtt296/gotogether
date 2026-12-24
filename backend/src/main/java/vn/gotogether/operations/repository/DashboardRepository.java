package vn.gotogether.operations.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Repository;

/** Số liệu Dashboard (ADM-02), chỉ đọc. Lượt bị hủy ở ADM-15 không tính (BR-02). */
@Repository
@RequiredArgsConstructor
public class DashboardRepository {

  private final JdbcTemplate jdbc;

  /** {@code null} là không lọc. */
  public record Scope(Long cityId, Long seasonId) {}

  public record SeasonRow(long id, String name, LocalDate startDate, LocalDate endDate) {}

  public record MonthRow(long active, long achieved) {}

  public record MissionRate(long attempted, long completed) {}

  public record AgeRow(int birthYear, String gender, long users) {}

  /** Các mùa đã bắt đầu của thành phố, mới nhất trước. */
  public List<SeasonRow> seasons(long cityId, LocalDate today) {
    return jdbc.query(
        """
        SELECT id, name, start_date, end_date FROM season
        WHERE city_id = ? AND NOT deleted AND published_at IS NOT NULL AND cancelled_at IS NULL
          AND start_date <= ?
        ORDER BY start_date DESC
        """,
        (rs, i) ->
            new SeasonRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getObject("start_date", LocalDate.class),
                rs.getObject("end_date", LocalDate.class)),
        cityId,
        today);
  }

  /** Ngày bắt đầu của mùa đầu tiên, mọi thành phố. */
  public Optional<LocalDate> firstSeasonStart() {
    return Optional.ofNullable(
        jdbc.queryForObject(
            """
            SELECT MIN(start_date) FROM season
            WHERE NOT deleted AND published_at IS NOT NULL AND cancelled_at IS NULL
            """,
            LocalDate.class));
  }

  /**
   * BR-01: nhóm hoạt động là nhóm có từ 1 lượt hoàn thành và từ 2 người từng ở trong nhóm trong
   * tháng đó, kể cả nhóm đã giải tán sau này.
   */
  public Map<YearMonth, MonthRow> goKill(Scope scope, YearMonth from, YearMonth to, ZoneId zone) {
    List<Object> args = new ArrayList<>();
    args.add(zone.getId());
    args.add(start(from, zone));
    args.add(start(to.plusMonths(1), zone));
    String filter = filter(scope, args);
    args.add(zone.getId());
    args.add(zone.getId());
    Map<YearMonth, MonthRow> result = new HashMap<>();
    jdbc.query(
        """
        WITH done AS (
          SELECT c.group_id, date_trunc('month', c.completed_at AT TIME ZONE ?) AS month,
                 COUNT(*) AS n
          FROM mission_completion c
          WHERE c.status = 'VALID' AND c.completed_at >= ? AND c.completed_at < ? %s
          GROUP BY 1, 2
        )
        SELECT d.month::date AS month, COUNT(*) AS active,
               COUNT(*) FILTER (WHERE d.n >= 2) AS achieved
        FROM done d
        WHERE (SELECT COUNT(DISTINCT m.user_id) FROM group_member m
                WHERE m.group_id = d.group_id
                  AND m.joined_at < (d.month + interval '1 month') AT TIME ZONE ?
                  AND (m.left_at IS NULL OR m.left_at >= d.month AT TIME ZONE ?)) >= 2
        GROUP BY d.month
        """
            .formatted(filter),
        (RowCallbackHandler)
            rs ->
                result.put(
                    YearMonth.from(rs.getObject("month", LocalDate.class)),
                    new MonthRow(rs.getLong("active"), rs.getLong("achieved"))),
        args.toArray());
    return result;
  }

  /** Số nhóm có từ 1 lượt hoàn thành trong khoảng [from, to). */
  public long activeGroups(Scope scope, Instant from, Instant to) {
    return countCompletions("COUNT(DISTINCT c.group_id)", scope, from, to);
  }

  public long completions(Scope scope, Instant from, Instant to) {
    return countCompletions("COUNT(*)", scope, from, to);
  }

  /** Cặp nhóm – nhiệm vụ đã check-in trong khoảng [from, to) và số cặp đã hoàn thành trong đó. */
  public MissionRate missionRate(Scope scope, Instant from, Instant to) {
    List<Object> args = new ArrayList<>(List.of(Timestamp.from(from), Timestamp.from(to)));
    String filter = "";
    if (scope.cityId() != null) {
      filter += " AND s.city_id = ?";
      args.add(scope.cityId());
    }
    if (scope.seasonId() != null) {
      filter += " AND s.season_id = ?";
      args.add(scope.seasonId());
    }
    return jdbc.queryForObject(
        """
        SELECT COUNT(*) AS attempted, COUNT(*) FILTER (WHERE EXISTS (
                 SELECT 1 FROM mission_completion c
                 WHERE c.group_id = a.group_id AND c.mission_schedule_id = a.mission_schedule_id
                   AND c.status = 'VALID')) AS completed
        FROM (
          SELECT DISTINCT t.group_id, t.mission_schedule_id
          FROM mission_attempt t
          JOIN mission_schedule s ON s.id = t.mission_schedule_id
          WHERE t.checkin_at >= ? AND t.checkin_at < ? %s
        ) a
        """
            .formatted(filter),
        (rs, i) -> new MissionRate(rs.getLong("attempted"), rs.getLong("completed")),
        args.toArray());
  }

  /** Người hoàn tất hồ sơ trong khoảng [from, to), theo thành phố chính. */
  public long newUsers(Long cityId, Instant from, Instant to) {
    List<Object> args = new ArrayList<>(List.of(Timestamp.from(from), Timestamp.from(to)));
    return jdbc.queryForObject(
        "SELECT COUNT(*) FROM app_user u"
            + " WHERE u.profile_completed_at >= ? AND u.profile_completed_at < ?"
            + mainCity(cityId, args),
        Long.class,
        args.toArray());
  }

  /** BR-03: chỉ dùng năm sinh. Người đã có hồ sơ trước {@code before} và chưa xóa tài khoản. */
  public List<AgeRow> ages(Long cityId, Instant before) {
    List<Object> args = new ArrayList<>(List.of(Timestamp.from(before)));
    return jdbc.query(
        "SELECT u.birth_year, u.gender, COUNT(*) AS users FROM app_user u"
            + " WHERE u.profile_completed_at < ? AND u.birth_year IS NOT NULL"
            + " AND u.status <> 'DELETED' AND NOT u.deleted"
            + mainCity(cityId, args)
            + " GROUP BY u.birth_year, u.gender",
        (rs, i) -> new AgeRow(rs.getInt("birth_year"), rs.getString("gender"), rs.getLong("users")),
        args.toArray());
  }

  private long countCompletions(String count, Scope scope, Instant from, Instant to) {
    List<Object> args = new ArrayList<>(List.of(Timestamp.from(from), Timestamp.from(to)));
    return jdbc.queryForObject(
        "SELECT "
            + count
            + " FROM mission_completion c"
            + " WHERE c.status = 'VALID' AND c.completed_at >= ? AND c.completed_at < ?"
            + filter(scope, args),
        Long.class,
        args.toArray());
  }

  private static String filter(Scope scope, List<Object> args) {
    String filter = "";
    if (scope.cityId() != null) {
      filter += " AND c.city_id = ?";
      args.add(scope.cityId());
    }
    if (scope.seasonId() != null) {
      filter += " AND c.season_id = ?";
      args.add(scope.seasonId());
    }
    return filter;
  }

  private static String mainCity(Long cityId, List<Object> args) {
    if (cityId == null) {
      return "";
    }
    args.add(cityId);
    return " AND u.main_city_id = ?";
  }

  private static Timestamp start(YearMonth month, ZoneId zone) {
    return Timestamp.from(month.atDay(1).atStartOfDay(zone).toInstant());
  }
}
