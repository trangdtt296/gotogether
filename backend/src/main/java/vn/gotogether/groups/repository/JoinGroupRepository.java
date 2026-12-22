package vn.gotogether.groups.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Tra nhóm theo mã mời, yêu cầu tham gia và lần nhập sai mã (APP-14). */
@Repository
@RequiredArgsConstructor
public class JoinGroupRepository {

  private final JdbcTemplate jdbc;

  /**
   * @param avatarKey khóa file ảnh nhóm; {@code null} khi chưa có hoặc đã bị ẩn (ADM-17)
   */
  public record CodeRow(
      long id,
      String name,
      String avatarKey,
      long cityId,
      String leaderName,
      int memberCount,
      boolean active) {}

  public Optional<CodeRow> findByCode(String code) {
    return jdbc
        .query(
            """
            SELECT g.id, g.name, g.city_id, u.display_name AS leader_name,
                   CASE WHEN g.avatar_hidden THEN NULL ELSE g.avatar_url END AS avatar_key,
                   (SELECT COUNT(*) FROM group_member m
                     WHERE m.group_id = g.id AND m.left_at IS NULL) AS member_count,
                   g.status = 'ACTIVE' AND NOT g.deleted AS active
            FROM player_group g
            JOIN app_user u ON u.id = g.leader_user_id
            WHERE g.invite_code = ?
            """,
            (rs, i) ->
                new CodeRow(
                    rs.getLong("id"),
                    rs.getString("name"),
                    rs.getString("avatar_key"),
                    rs.getLong("city_id"),
                    rs.getString("leader_name"),
                    rs.getInt("member_count"),
                    rs.getBoolean("active")),
            code)
        .stream()
        .findFirst();
  }

  /**
   * Thời điểm các lần sai gần nhất của tài khoản hoặc thiết bị, mới nhất đứng đầu (BR-07).
   *
   * @param deviceId {@code null} khi app không gửi
   */
  public List<Instant> recentFailures(long userId, String deviceId, int limit) {
    return jdbc.query(
        """
        SELECT failed_at FROM group_code_failure
        WHERE user_id = ? OR device_id = ?
        ORDER BY failed_at DESC LIMIT ?
        """,
        (rs, i) -> rs.getTimestamp("failed_at").toInstant(),
        userId,
        deviceId,
        limit);
  }

  public void addFailure(long userId, String deviceId, Instant at) {
    jdbc.update(
        "INSERT INTO group_code_failure (user_id, device_id, failed_at) VALUES (?, ?, ?)",
        userId,
        deviceId,
        Timestamp.from(at));
  }

  /** Đang chờ duyệt vào đúng nhóm này. */
  public boolean hasPendingRequest(long userId, long groupId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM group_join_request"
                + " WHERE user_id = ? AND group_id = ? AND status = 'PENDING')",
            Boolean.class,
            userId,
            groupId));
  }

  /** Người này từng bị trưởng nhóm xóa khỏi nhóm (APP-14 E4). */
  public boolean wasRemoved(long userId, long groupId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM group_member"
                + " WHERE user_id = ? AND group_id = ? AND leave_reason = 'REMOVED')",
            Boolean.class,
            userId,
            groupId));
  }

  /** BR-08: mỗi thành phố chỉ 1 yêu cầu chờ duyệt, yêu cầu cũ bị hủy. */
  public void cancelPending(long userId, long cityId, Instant at) {
    jdbc.update(
        "UPDATE group_join_request SET status = 'CANCELLED', decided_at = ?"
            + " WHERE user_id = ? AND city_id = ? AND status = 'PENDING'",
        Timestamp.from(at),
        userId,
        cityId);
  }

  /** APP-42 BR-03: hủy mọi yêu cầu vào nhóm đang chờ và xóa nhật ký nhập sai mã của người dùng. */
  public void forgetUser(long userId, Instant at) {
    jdbc.update(
        "UPDATE group_join_request SET status = 'CANCELLED', decided_at = ?"
            + " WHERE user_id = ? AND status = 'PENDING'",
        Timestamp.from(at),
        userId);
    jdbc.update("DELETE FROM group_code_failure WHERE user_id = ?", userId);
  }

  public void insertRequest(
      long groupId, long userId, long cityId, boolean wasRemovedBefore, Instant at) {
    jdbc.update(
        """
        INSERT INTO group_join_request
            (group_id, user_id, city_id, was_removed_before, requested_at)
        VALUES (?, ?, ?, ?, ?)
        """,
        groupId,
        userId,
        cityId,
        wasRemovedBefore,
        Timestamp.from(at));
  }
}
