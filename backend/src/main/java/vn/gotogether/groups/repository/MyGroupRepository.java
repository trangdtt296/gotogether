package vn.gotogether.groups.repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Truy vấn đọc các nhóm một người đang tham gia ({@code player_group}, {@code group_member}). */
@Repository
@RequiredArgsConstructor
public class MyGroupRepository {

  private static final String ACTIVE_MEMBERSHIP =
      """
      FROM group_member me
      JOIN player_group g ON g.id = me.group_id AND g.status = 'ACTIVE' AND NOT g.deleted
      WHERE me.user_id = ? AND me.left_at IS NULL
      """;

  private final JdbcTemplate jdbc;

  /**
   * @param avatarKey khóa file ảnh nhóm; {@code null} khi chưa có hoặc đã bị ẩn (ADM-17)
   * @param lastJoinedAt lần gần nhất có người vào nhóm (BR-02)
   */
  public record MyGroupRow(
      long id,
      String name,
      String avatarKey,
      long cityId,
      int memberCount,
      boolean leader,
      Instant lastJoinedAt) {}

  public record InviteRow(
      long id, String name, String avatarKey, int memberCount, boolean leader, String inviteCode) {}

  public record PendingRow(
      long groupId, String groupName, String avatarKey, long cityId, int memberCount) {}

  /** Yêu cầu vào nhóm đang chờ duyệt, mới nhất đứng đầu (APP-14 bước 5). */
  public List<PendingRow> findPendingRequests(long userId) {
    return jdbc.query(
        """
        SELECT g.id, g.name, r.city_id,
               CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key,
               (SELECT COUNT(*) FROM group_member m
                 WHERE m.group_id = g.id AND m.left_at IS NULL) AS member_count
        FROM group_join_request r
        JOIN player_group g ON g.id = r.group_id AND g.status = 'ACTIVE' AND NOT g.deleted
        WHERE r.user_id = ? AND r.status = 'PENDING'
        ORDER BY r.requested_at DESC
        """,
        (rs, i) ->
            new PendingRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getString("avatar_key"),
                rs.getLong("city_id"),
                rs.getInt("member_count")),
        userId);
  }

  public List<MyGroupRow> findActive(long userId) {
    return jdbc.query(
        """
        SELECT g.id, g.name,
               CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key,
               g.city_id,
               (SELECT COUNT(*) FROM group_member m
                 WHERE m.group_id = g.id AND m.left_at IS NULL) AS member_count,
               me.role = 'LEADER' AS leader,
               (SELECT MAX(m.joined_at) FROM group_member m WHERE m.group_id = g.id) AS last_joined_at
        """
            + ACTIVE_MEMBERSHIP,
        (rs, i) ->
            new MyGroupRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getString("avatar_key"),
                rs.getLong("city_id"),
                rs.getInt("member_count"),
                rs.getBoolean("leader"),
                rs.getTimestamp("last_joined_at").toInstant()),
        userId);
  }

  /** Thông tin mời của một nhóm; rỗng khi người này không phải thành viên đang hoạt động. */
  public Optional<InviteRow> findInvite(long groupId, long userId) {
    return jdbc
        .query(
            """
            SELECT g.id, g.name, g.invite_code,
                   CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key,
                   (SELECT COUNT(*) FROM group_member m
                     WHERE m.group_id = g.id AND m.left_at IS NULL) AS member_count,
                   me.role = 'LEADER' AS leader
            """
                + ACTIVE_MEMBERSHIP
                + " AND g.id = ?",
            (rs, i) ->
                new InviteRow(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("avatar_key"),
                    rs.getInt("member_count"),
                    rs.getBoolean("leader"),
                    rs.getString("invite_code")),
            userId,
            groupId)
        .stream()
        .findFirst();
  }

  public record MemberRow(long userId, String name, String avatar, boolean leader) {}

  /** APP-15 BR-01: trưởng nhóm đứng đầu, còn lại theo thứ tự vào nhóm. */
  public List<MemberRow> findMembers(long groupId) {
    return jdbc.query(
        """
        SELECT m.user_id, u.display_name, m.role = 'LEADER' AS leader,
               CASE WHEN u.avatar_hidden THEN NULL ELSE u.avatar_url END AS avatar
        FROM group_member m
        JOIN app_user u ON u.id = m.user_id
        WHERE m.group_id = ? AND m.left_at IS NULL
        ORDER BY (m.role = 'LEADER') DESC, m.joined_at, m.id
        """,
        (rs, i) ->
            new MemberRow(
                rs.getLong("user_id"),
                rs.getString("display_name"),
                rs.getString("avatar"),
                rs.getBoolean("leader")),
        groupId);
  }

  /** APP-46 E2: nhóm bị người khác (trưởng nhóm) giải tán lúc người này còn là thành viên. */
  public List<Long> findDissolvedIds(long userId) {
    return jdbc.queryForList(
        """
        SELECT g.id
        FROM group_member me
        JOIN player_group g ON g.id = me.group_id
        WHERE me.user_id = ? AND me.leave_reason = 'DISSOLVED' AND g.leader_user_id <> ?
        """,
        Long.class,
        userId,
        userId);
  }

  /** Mã các thành viên còn trong nhóm. */
  public List<Long> findActiveMemberIds(long groupId) {
    return jdbc.queryForList(
        "SELECT user_id FROM group_member WHERE group_id = ? AND left_at IS NULL ORDER BY id",
        Long.class,
        groupId);
  }

  public int countActive(long userId) {
    Integer count =
        jdbc.queryForObject("SELECT COUNT(*) " + ACTIVE_MEMBERSHIP, Integer.class, userId);
    return count == null ? 0 : count;
  }
}
