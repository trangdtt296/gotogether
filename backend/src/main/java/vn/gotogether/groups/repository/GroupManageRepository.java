package vn.gotogether.groups.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Quản lý thành viên, thông tin nhóm và yêu cầu vào nhóm (APP-16). */
@Repository
@RequiredArgsConstructor
public class GroupManageRepository {

  private final JdbcTemplate jdbc;

  /** Một người đang ở trong nhóm còn hoạt động. */
  /** Người có yêu cầu vào nhóm không được duyệt. */
  public record DeclinedRequest(long userId, String groupName) {}

  public record Member(long userId, String name, boolean leader) {}

  public record RequestRow(
      long id,
      long userId,
      long cityId,
      String name,
      String avatar,
      Instant requestedAt,
      boolean wasRemovedBefore) {}

  public Optional<Member> findMember(long groupId, long userId) {
    return jdbc
        .query(
            """
            SELECT m.user_id, u.display_name, m.role = 'LEADER' AS leader
            FROM group_member m
            JOIN player_group g ON g.id = m.group_id AND g.status = 'ACTIVE' AND NOT g.deleted
            JOIN app_user u ON u.id = m.user_id
            WHERE m.group_id = ? AND m.user_id = ? AND m.left_at IS NULL
            """,
            (rs, i) ->
                new Member(
                    rs.getLong("user_id"), rs.getString("display_name"), rs.getBoolean("leader")),
            groupId,
            userId)
        .stream()
        .findFirst();
  }

  /** Yêu cầu đang chờ của tài khoản còn hoạt động, gửi trước đứng đầu. */
  public List<RequestRow> findPendingRequests(long groupId) {
    return jdbc.query(
        """
        SELECT r.id, r.user_id, r.city_id, u.display_name, r.requested_at, r.was_removed_before,
               CASE WHEN u.avatar_hidden THEN NULL ELSE u.avatar_url END AS avatar
        FROM group_join_request r
        JOIN app_user u ON u.id = r.user_id AND u.status = 'ACTIVE'
        WHERE r.group_id = ? AND r.status = 'PENDING'
        ORDER BY r.requested_at, r.id
        """,
        (rs, i) ->
            new RequestRow(
                rs.getLong("id"),
                rs.getLong("user_id"),
                rs.getLong("city_id"),
                rs.getString("display_name"),
                rs.getString("avatar"),
                rs.getTimestamp("requested_at").toInstant(),
                rs.getBoolean("was_removed_before")),
        groupId);
  }

  /** APP-16 BR-10: yêu cầu gửi trước {@code cutoff} thì hết hạn. */
  public List<DeclinedRequest> expireRequests(Instant cutoff, Instant now) {
    return jdbc.query(
        """
        UPDATE group_join_request r SET status = 'CANCELLED', decided_at = ?
        FROM player_group g
        WHERE g.id = r.group_id AND r.status = 'PENDING' AND r.requested_at < ?
        RETURNING r.user_id, g.name
        """,
        (rs, i) -> new DeclinedRequest(rs.getLong("user_id"), rs.getString("name")),
        Timestamp.from(now),
        Timestamp.from(cutoff));
  }

  public String userName(long userId) {
    return jdbc.queryForObject(
        "SELECT display_name FROM app_user WHERE id = ?", String.class, userId);
  }

  public String groupName(long groupId) {
    return jdbc.queryForObject("SELECT name FROM player_group WHERE id = ?", String.class, groupId);
  }

  public void decide(long requestId, String status, long decidedBy, Instant at) {
    jdbc.update(
        "UPDATE group_join_request SET status = ?, decided_at = ?, decided_by_user_id = ?"
            + " WHERE id = ?",
        status,
        Timestamp.from(at),
        decidedBy,
        requestId);
  }

  /** Đánh dấu đã chào người vừa được duyệt; trả {@code true} đúng 1 lần. */
  public boolean markWelcomed(long groupId, long userId, Instant at) {
    return jdbc.update(
            "UPDATE group_join_request SET welcomed_at = ?"
                + " WHERE group_id = ? AND user_id = ? AND status = 'APPROVED'"
                + " AND welcomed_at IS NULL",
            Timestamp.from(at),
            groupId,
            userId)
        > 0;
  }

  public void insertMember(long groupId, long userId, long cityId, Instant joinedAt) {
    jdbc.update(
        """
        INSERT INTO group_member (group_id, user_id, city_id, role, joined_at)
        VALUES (?, ?, ?, 'MEMBER', ?)
        """,
        groupId,
        userId,
        cityId,
        Timestamp.from(joinedAt));
  }

  public void remove(long groupId, long userId, Instant at) {
    jdbc.update(
        """
        UPDATE group_member SET left_at = ?, leave_reason = 'REMOVED'
        WHERE group_id = ? AND user_id = ? AND left_at IS NULL
        """,
        Timestamp.from(at),
        groupId,
        userId);
  }

  /**
   * APP-16 BR-08: người nhận quyền trưởng nhóm tự động là thành viên vào nhóm sớm nhất (theo lúc
   * được duyệt vào); ưu tiên người không đang chờ xóa tài khoản.
   */
  public Optional<Long> earliestOtherMember(long groupId, long exceptUserId) {
    return jdbc
        .queryForList(
            """
            SELECT m.user_id
            FROM group_member m
            JOIN app_user u ON u.id = m.user_id
            WHERE m.group_id = ? AND m.left_at IS NULL AND m.user_id <> ?
            ORDER BY (u.status = 'LOCKED'), (u.status = 'PENDING_DELETION'), m.joined_at, m.id
            LIMIT 1
            """,
            Long.class,
            groupId,
            exceptUserId)
        .stream()
        .findFirst();
  }

  /** Trưởng nhóm hiện tại nếu đang bị admin khóa (ADM-16). */
  public Optional<Long> lockedLeader(long groupId) {
    return jdbc
        .queryForList(
            """
            SELECT m.user_id FROM group_member m
            JOIN app_user u ON u.id = m.user_id AND u.status = 'LOCKED'
            WHERE m.group_id = ? AND m.left_at IS NULL AND m.role = 'LEADER'
            """,
            Long.class,
            groupId)
        .stream()
        .findFirst();
  }

  /** BR-02: hạ trưởng nhóm cũ trước để chỉ mục "1 trưởng nhóm" không bị vi phạm. */
  public void transferLeader(long groupId, long fromUserId, long toUserId, Instant at) {
    jdbc.update(
        "UPDATE group_member SET role = 'MEMBER'"
            + " WHERE group_id = ? AND user_id = ? AND left_at IS NULL",
        groupId,
        fromUserId);
    jdbc.update(
        "UPDATE group_member SET role = 'LEADER'"
            + " WHERE group_id = ? AND user_id = ? AND left_at IS NULL",
        groupId,
        toUserId);
    jdbc.update(
        "UPDATE player_group SET leader_user_id = ?, updated_at = ? WHERE id = ?",
        toUserId,
        Timestamp.from(at),
        groupId);
  }

  public void rename(long groupId, String name, Instant at) {
    jdbc.update(
        "UPDATE player_group SET name = ?, updated_at = ? WHERE id = ?",
        name,
        Timestamp.from(at),
        groupId);
  }

  public void changeAvatar(long groupId, String avatarKey, Instant at) {
    jdbc.update(
        "UPDATE player_group SET avatar_url = ?, avatar_hidden = FALSE, updated_at = ?"
            + " WHERE id = ?",
        avatarKey,
        Timestamp.from(at),
        groupId);
  }
}
