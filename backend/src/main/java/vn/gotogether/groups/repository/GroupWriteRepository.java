package vn.gotogether.groups.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Ghi nhóm và thành viên ({@code player_group}, {@code group_member}). */
@Repository
@RequiredArgsConstructor
public class GroupWriteRepository {

  private final JdbcTemplate jdbc;

  /**
   * @param leader người này là trưởng nhóm
   * @param memberCount số thành viên đang ở nhóm
   */
  public record Membership(
      long groupId, String groupName, long cityId, boolean leader, int memberCount) {}

  /** Các nhóm đang tham gia, mỗi thành phố tối đa 1 (QĐ-01). */
  public List<Membership> activeMemberships(long userId) {
    return jdbc.query(
        """
        SELECT g.id, g.name, me.city_id, me.role = 'LEADER' AS leader,
               (SELECT COUNT(*) FROM group_member m
                 WHERE m.group_id = g.id AND m.left_at IS NULL) AS member_count
        FROM group_member me
        JOIN player_group g ON g.id = me.group_id AND g.status = 'ACTIVE' AND NOT g.deleted
        WHERE me.user_id = ? AND me.left_at IS NULL
        """,
        (rs, i) ->
            new Membership(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getLong("city_id"),
                rs.getBoolean("leader"),
                rs.getInt("member_count")),
        userId);
  }

  /** Khóa dòng nhóm tới hết giao dịch để số thành viên không đổi khi đang rời. */
  public void lockGroup(long groupId) {
    jdbc.queryForList("SELECT id FROM player_group WHERE id = ? FOR UPDATE", groupId);
  }

  /** Đã từng ở một nhóm nào đó của thành phố này (kể cả đã rời). */
  public boolean hasJoinedCity(long userId, long cityId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM group_member WHERE user_id = ? AND city_id = ?)",
            Boolean.class,
            userId,
            cityId));
  }

  /**
   * Số lần đổi nhóm ở thành phố kể từ {@code since}: lượt vào nhóm mà trước đó đã từng ở nhóm khác
   * cùng thành phố (BR-10 của APP-14, lần đầu không tính).
   */
  public int countSwitches(long userId, long cityId, Instant since) {
    Integer count =
        jdbc.queryForObject(
            """
            SELECT COUNT(*) FROM group_member m
            WHERE m.user_id = ? AND m.city_id = ? AND m.joined_at >= ?
              AND EXISTS (SELECT 1 FROM group_member p
                           WHERE p.user_id = m.user_id AND p.city_id = m.city_id
                             AND p.joined_at < m.joined_at)
            """,
            Integer.class,
            userId,
            cityId,
            Timestamp.from(since));
    return count == null ? 0 : count;
  }

  /** Thời điểm bắt đầu tuần chơi đang diễn ra của mùa thành phố (QĐ-75, QĐ-77). */
  public Optional<Instant> currentSeasonWeekStart(long cityId, Instant now) {
    return jdbc
        .query(
            """
            SELECT w.start_at FROM season_week w
            JOIN season s ON s.id = w.season_id AND NOT s.deleted AND s.city_id = ?
                AND s.published_at IS NOT NULL
            WHERE w.start_at <= ? AND w.end_at >= ?
            LIMIT 1
            """,
            (rs, i) -> rs.getTimestamp("start_at").toInstant(),
            cityId,
            Timestamp.from(now),
            Timestamp.from(now))
        .stream()
        .findFirst();
  }

  public boolean inviteCodeExists(String code) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM player_group WHERE invite_code = ?)",
            Boolean.class,
            code));
  }

  public long insertGroup(
      long cityId, String name, String avatarKey, String inviteCode, long leaderUserId) {
    return jdbc.queryForObject(
        """
        INSERT INTO player_group (city_id, name, avatar_url, invite_code, leader_user_id)
        VALUES (?, ?, ?, ?, ?) RETURNING id
        """,
        Long.class,
        cityId,
        name,
        avatarKey,
        inviteCode,
        leaderUserId);
  }

  public void insertLeader(long groupId, long userId, long cityId, Instant joinedAt) {
    jdbc.update(
        """
        INSERT INTO group_member (group_id, user_id, city_id, role, joined_at)
        VALUES (?, ?, ?, 'LEADER', ?)
        """,
        groupId,
        userId,
        cityId,
        Timestamp.from(joinedAt));
  }

  public void leave(long groupId, long userId, Instant at) {
    jdbc.update(
        """
        UPDATE group_member SET left_at = ?, leave_reason = 'LEFT'
        WHERE group_id = ? AND user_id = ? AND left_at IS NULL
        """,
        Timestamp.from(at),
        groupId,
        userId);
  }

  /** APP-42 BR-03: rời nhóm vì tài khoản đã xóa vĩnh viễn. */
  public void leaveDeletedAccount(long groupId, long userId, Instant at) {
    jdbc.update(
        """
        UPDATE group_member SET left_at = ?, leave_reason = 'ACCOUNT_DELETED'
        WHERE group_id = ? AND user_id = ? AND left_at IS NULL
        """,
        Timestamp.from(at),
        groupId,
        userId);
  }

  /** Giải tán nhóm và hủy các yêu cầu đang chờ duyệt (BR-09: điểm mùa không còn tính). */
  public void dissolve(long groupId, Instant at) {
    // Mọi thành viên thôi ở nhóm để lập hoặc vào được nhóm khác cùng thành phố (QĐ-01)
    jdbc.update(
        "UPDATE group_member SET left_at = ?, leave_reason = 'DISSOLVED'"
            + " WHERE group_id = ? AND left_at IS NULL",
        Timestamp.from(at),
        groupId);
    jdbc.update(
        "UPDATE player_group SET status = 'DISSOLVED', dissolved_at = ?, updated_at = ?"
            + " WHERE id = ?",
        Timestamp.from(at),
        Timestamp.from(at),
        groupId);
    jdbc.update(
        "UPDATE group_join_request SET status = 'CANCELLED', decided_at = ?"
            + " WHERE group_id = ? AND status = 'PENDING'",
        Timestamp.from(at),
        groupId);
  }
}
