package vn.gotogether.leaderboard.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.stereotype.Repository;

/** Bảng xếp hạng cho app (APP-27, 28) và Web admin (ADM-27). */
@Repository
@RequiredArgsConstructor
public class LeaderboardRepository {

  private final JdbcTemplate jdbc;

  public record SeasonRow(long id, String name, Instant endAt, boolean finalized) {

    /** Đã qua ngày kết thúc; chưa thì mùa đang chạy. */
    public boolean ended(Instant now) {
      return now.isAfter(endAt.plusSeconds(1));
    }
  }

  public record MemberRow(String name, boolean leader) {}

  public record RankRow(int rank, long groupId, String name, String avatarKey, int points) {}

  public record GroupRow(long groupId, String name, String avatarKey) {}

  /**
   * @param active nhóm còn hoạt động (chưa giải tán, chưa xóa)
   * @param mine người xem đang là thành viên
   */
  public record GroupInfo(
      long cityId, String name, String avatarKey, boolean active, int memberCount, boolean mine) {}

  public record WeekPoints(
      int weekNo, Instant startAt, Instant endAt, int points, int completions) {}

  /**
   * Bảng của một mùa, dùng chung cho APP-27, APP-28, ADM-27 (BR-03 của ADM-27). Mùa đã chốt đọc
   * bảng chốt; mùa đang chạy ẩn nhóm ngay khi giải tán; mùa đã hết giữ nhóm còn lúc kết thúc.
   */
  public List<RankRow> ranking(long cityId, SeasonRow season, Instant now) {
    return season.finalized()
        ? snapshot(cityId, season.id())
        : live(cityId, season.id(), season.ended(now) ? season.endAt() : now);
  }

  /**
   * ADM-27 BR-08: thành viên của các nhóm tại {@code at}; {@code at} null là thành viên hiện tại.
   * BR-09: chỉ lấy tên. Trưởng nhóm đứng đầu, còn lại theo thứ tự vào nhóm.
   */
  public Map<Long, List<MemberRow>> members(Collection<Long> groupIds, Instant at) {
    if (groupIds.isEmpty()) {
      return Map.of();
    }
    String period =
        at == null
            ? "m.left_at IS NULL"
            : "m.joined_at <= ? AND (m.left_at IS NULL OR m.left_at > ?)";
    List<Object> args = new ArrayList<>(groupIds);
    if (at != null) {
      args.add(Timestamp.from(at));
      args.add(Timestamp.from(at));
    }
    Map<Long, List<MemberRow>> result = new HashMap<>();
    jdbc.query(
        """
        SELECT m.group_id, u.display_name, m.role = 'LEADER' AS leader
        FROM group_member m JOIN app_user u ON u.id = m.user_id
        WHERE m.group_id IN (%s) AND %s
        ORDER BY m.group_id, leader DESC, m.joined_at, m.id
        """
            .formatted(String.join(",", Collections.nCopies(groupIds.size(), "?")), period),
        (RowCallbackHandler)
            rs ->
                result
                    .computeIfAbsent(rs.getLong("group_id"), k -> new ArrayList<>())
                    .add(new MemberRow(rs.getString("display_name"), rs.getBoolean("leader"))),
        args.toArray());
    return result;
  }

  /** APP-28 STT 1. */
  public Optional<GroupInfo> group(long groupId, long userId) {
    return jdbc
        .query(
            """
            SELECT g.city_id, g.name,
                   CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key,
                   g.status = 'ACTIVE' AND NOT g.deleted AS active,
                   (SELECT COUNT(*) FROM group_member m
                     WHERE m.group_id = g.id AND m.left_at IS NULL) AS member_count,
                   EXISTS (SELECT 1 FROM group_member m
                            WHERE m.group_id = g.id AND m.user_id = ? AND m.left_at IS NULL) AS mine
            FROM player_group g WHERE g.id = ?
            """,
            (rs, i) ->
                new GroupInfo(
                    rs.getLong("city_id"),
                    rs.getString("name"),
                    rs.getString("avatar_key"),
                    rs.getBoolean("active"),
                    rs.getInt("member_count"),
                    rs.getBoolean("mine")),
            userId,
            groupId)
        .stream()
        .findFirst();
  }

  /** APP-28 STT 3: điểm và số lượt hợp lệ của nhóm theo từng tuần, đủ các tuần của mùa. */
  public List<WeekPoints> weekPoints(long seasonId, long groupId) {
    return jdbc.query(
        """
        SELECT w.week_no, w.start_at, w.end_at,
               COALESCE(SUM(c.points), 0) AS points, COUNT(c.id) AS completions
        FROM season_week w
        LEFT JOIN mission_completion c
               ON c.season_week_id = w.id AND c.group_id = ? AND c.status = 'VALID'
        WHERE w.season_id = ?
        GROUP BY w.id, w.week_no, w.start_at, w.end_at
        ORDER BY w.week_no
        """,
        (rs, i) ->
            new WeekPoints(
                rs.getInt("week_no"),
                rs.getTimestamp("start_at").toInstant(),
                rs.getTimestamp("end_at").toInstant(),
                rs.getInt("points"),
                rs.getInt("completions")),
        groupId,
        seasonId);
  }

  /** Thành phố chính trong hồ sơ; đọc thẳng bảng để không tạo vòng phụ thuộc với module users. */
  public Optional<Long> mainCity(long userId) {
    return jdbc
        .queryForList(
            "SELECT main_city_id FROM app_user WHERE id = ? AND main_city_id IS NOT NULL",
            Long.class,
            userId)
        .stream()
        .findFirst();
  }

  /** Các mùa đã bắt đầu của thành phố, mới nhất đứng đầu. */
  public List<SeasonRow> seasons(long cityId, Instant now) {
    return jdbc.query(
        """
        SELECT s.id, s.name, MAX(w.end_at) AS end_at, s.finalized_at IS NOT NULL AS finalized
        FROM season s JOIN season_week w ON w.season_id = s.id
        WHERE s.city_id = ? AND NOT s.deleted AND s.published_at IS NOT NULL
          AND s.cancelled_at IS NULL
        GROUP BY s.id, s.name, s.finalized_at
        HAVING MIN(w.start_at) <= ?
        ORDER BY MIN(w.start_at) DESC
        """,
        (rs, i) ->
            new SeasonRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getTimestamp("end_at").toInstant(),
                rs.getBoolean("finalized")),
        cityId,
        Timestamp.from(now));
  }

  /**
   * Bảng đang chạy: thứ tự BR-04 (QĐ-59): điểm cao hơn → đạt số điểm đó sớm hơn → nhiều nhiệm vụ
   * Khó hơn → nhóm tạo sớm hơn. BR-10: nhóm giải tán trước {@code aliveAt} không có mặt.
   */
  public List<RankRow> live(long cityId, long seasonId, Instant aliveAt) {
    return jdbc.query(
        """
        SELECT ROW_NUMBER() OVER (
                   ORDER BY t.points DESC, t.reached_at, t.hard_count DESC, t.created_at,
                            t.group_id) AS rank_no,
               t.group_id, t.name, t.avatar_key, t.points
        FROM (
            SELECT g.id AS group_id, g.name, g.created_at,
                   CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key,
                   SUM(c.points) AS points,
                   MAX(c.completed_at) AS reached_at,
                   COUNT(*) FILTER (WHERE c.difficulty = 'HARD') AS hard_count
            FROM mission_completion c
            JOIN player_group g ON g.id = c.group_id
            WHERE c.city_id = ? AND c.season_id = ? AND c.status = 'VALID' AND NOT g.deleted
              AND (g.dissolved_at IS NULL OR g.dissolved_at >= ?)
            GROUP BY g.id
        ) t
        ORDER BY rank_no
        """,
        this::rankRow,
        cityId,
        seasonId,
        Timestamp.from(aliveAt));
  }

  /** Bảng đã chốt: điểm, hạng, tên nhóm không đổi nữa (BR-09, BR-10). */
  public List<RankRow> snapshot(long cityId, long seasonId) {
    return jdbc.query(
        """
        SELECT s.rank_no, s.group_id, s.group_name AS name,
               CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key, s.points
        FROM leaderboard_snapshot s JOIN player_group g ON g.id = s.group_id
        WHERE s.city_id = ? AND s.season_id = ?
        ORDER BY s.rank_no
        """,
        this::rankRow,
        cityId,
        seasonId);
  }

  /** Nhóm người dùng đang ở tại thành phố (tối đa 1). */
  public Optional<GroupRow> myGroup(long userId, long cityId) {
    return jdbc
        .query(
            """
            SELECT g.id, g.name,
                   CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key
            FROM group_member m JOIN player_group g ON g.id = m.group_id
            WHERE m.user_id = ? AND m.city_id = ? AND m.left_at IS NULL
              AND g.status = 'ACTIVE' AND NOT g.deleted
            """,
            (rs, i) ->
                new GroupRow(rs.getLong("id"), rs.getString("name"), rs.getString("avatar_key")),
            userId,
            cityId)
        .stream()
        .findFirst();
  }

  private RankRow rankRow(ResultSet rs, int i) throws SQLException {
    return new RankRow(
        rs.getInt("rank_no"),
        rs.getLong("group_id"),
        rs.getString("name"),
        rs.getString("avatar_key"),
        rs.getInt("points"));
  }
}
