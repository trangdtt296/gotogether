package vn.gotogether.moderation.repository;

import static vn.gotogether.moderation.repository.AdminUserRepository.instant;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.moderation.dto.response.AdminGroupDetail.AdminGroupFinalRank;
import vn.gotogether.moderation.dto.response.AdminGroupDetail.AdminGroupMember;
import vn.gotogether.moderation.dto.response.AdminGroupRow;
import vn.gotogether.moderation.dto.response.GroupCompletionRow;
import vn.gotogether.moderation.repository.AdminUserRepository.Slice;
import vn.gotogether.shared.persistence.SearchText;

/** Tra cứu nhóm (ADM-17). */
@Repository
@RequiredArgsConstructor
public class AdminGroupRepository {

  // Thành viên hiện tại; nhóm đã giải tán thì là người còn ở nhóm lúc giải tán
  private static final String CURRENT_MEMBER =
      """
      (m.left_at IS NULL
          OR (g.status = 'DISSOLVED' AND m.leave_reason = 'DISSOLVED'))
      """;

  private final JdbcTemplate jdbc;

  public record GroupRecord(
      String name,
      String inviteCode,
      String cityName,
      String avatarKey,
      boolean avatarHidden,
      Instant createdAt,
      String status,
      Instant dissolvedAt,
      int completionCount,
      int stampCount) {}

  /**
   * @param keyword một phần tên nhóm hoặc đủ mã 6 ký tự; trống thì liệt kê mọi nhóm
   * @param cityId {@code null} là mọi thành phố
   */
  public Slice<AdminGroupRow> search(String keyword, Long cityId, int page, int size) {
    return AdminUserRepository.page(
        jdbc,
        "SELECT g.id, g.name, g.invite_code, c.name AS city_name, g.created_at, g.status,"
            + " coalesce(u.display_name, u.username) AS leader_name,"
            + " (SELECT count(*) FROM group_member m WHERE m.group_id = g.id AND "
            + CURRENT_MEMBER
            + ") AS member_count, count(*) OVER() AS total"
            + " FROM player_group g JOIN city c ON c.id = g.city_id"
            + " JOIN app_user u ON u.id = g.leader_user_id"
            + " WHERE NOT g.deleted AND (?::bigint IS NULL OR g.city_id = ?)"
            + " AND ("
            + SearchText.matches("g.name", keyword)
            + " OR g.invite_code = upper(?))"
            + " ORDER BY (g.invite_code = upper(?)) DESC, (g.status = 'ACTIVE') DESC,"
            + " g.created_at DESC, g.id DESC",
        (rs, i) ->
            new AdminGroupRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getString("invite_code"),
                rs.getString("city_name"),
                rs.getString("leader_name"),
                rs.getInt("member_count"),
                instant(rs, "created_at"),
                rs.getString("status")),
        page,
        size,
        cityId,
        cityId,
        SearchText.contains(keyword),
        keyword,
        keyword);
  }

  public Optional<GroupRecord> find(long groupId) {
    return jdbc
        .query(
            """
            SELECT g.name, g.invite_code, c.name AS city_name, g.avatar_url, g.avatar_hidden,
                   g.created_at, g.status, g.dissolved_at,
                   (SELECT count(*) FROM mission_completion mc
                     WHERE mc.group_id = g.id AND mc.status = 'VALID') AS completion_count,
                   (SELECT count(*) FROM stamp t
                     JOIN mission_completion mc ON mc.id = t.completion_id
                     WHERE mc.group_id = g.id AND t.status = 'ACTIVE') AS stamp_count
            FROM player_group g JOIN city c ON c.id = g.city_id
            WHERE g.id = ? AND NOT g.deleted
            """,
            (rs, i) ->
                new GroupRecord(
                    rs.getString("name"),
                    rs.getString("invite_code"),
                    rs.getString("city_name"),
                    rs.getString("avatar_url"),
                    rs.getBoolean("avatar_hidden"),
                    instant(rs, "created_at"),
                    rs.getString("status"),
                    instant(rs, "dissolved_at"),
                    rs.getInt("completion_count"),
                    rs.getInt("stamp_count")),
            groupId)
        .stream()
        .findFirst();
  }

  /** Trưởng nhóm đứng đầu, rồi theo ngày vào nhóm. */
  public List<AdminGroupMember> members(long groupId) {
    return jdbc.query(
        "SELECT u.id, u.username, u.display_name, m.role = 'LEADER' AS leader, m.joined_at,"
            + " u.status = 'DELETED' AS account_deleted,"
            + " (SELECT count(*) FROM completion_participant p"
            + "   JOIN mission_completion mc ON mc.id = p.completion_id AND mc.status = 'VALID'"
            + "   WHERE p.user_id = m.user_id AND mc.group_id = g.id) AS completion_count"
            + " FROM group_member m JOIN player_group g ON g.id = m.group_id"
            + " JOIN app_user u ON u.id = m.user_id WHERE g.id = ? AND "
            + CURRENT_MEMBER
            + " ORDER BY (m.role = 'LEADER') DESC, m.joined_at, m.id",
        (rs, i) ->
            new AdminGroupMember(
                rs.getLong("id"),
                rs.getString("username"),
                rs.getString("display_name"),
                rs.getBoolean("leader"),
                instant(rs, "joined_at"),
                rs.getInt("completion_count"),
                rs.getBoolean("account_deleted")),
        groupId);
  }

  /** BR-02, QĐ-59: bảng đã chốt giữ tên và hạng lúc chốt. */
  public List<AdminGroupFinalRank> finalRanks(long groupId) {
    return jdbc.query(
        """
        SELECT s.id, s.name, b.group_name, b.rank_no, b.points
        FROM leaderboard_snapshot b JOIN season s ON s.id = b.season_id
        WHERE b.group_id = ? ORDER BY b.finalized_at DESC, s.id DESC
        """,
        (rs, i) ->
            new AdminGroupFinalRank(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getString("group_name"),
                rs.getInt("rank_no"),
                rs.getInt("points")),
        groupId);
  }

  public Slice<GroupCompletionRow> completions(long groupId, int page, int size) {
    return AdminUserRepository.page(
        jdbc,
        """
        SELECT c.id, m.code, m.title, s.name AS season_name, c.difficulty, c.points,
               c.completed_at, c.status, c.face_count, c.photo_hidden,
               (SELECT count(*) FROM stamp t
                 WHERE t.completion_id = c.id AND t.status = 'ACTIVE') AS stamp_count,
               count(*) OVER() AS total
        FROM mission_completion c
        JOIN mission m ON m.id = c.mission_id
        JOIN season s ON s.id = c.season_id
        WHERE c.group_id = ?
        ORDER BY c.completed_at DESC, c.id DESC
        """,
        (rs, i) ->
            new GroupCompletionRow(
                rs.getLong("id"),
                rs.getString("code"),
                rs.getString("title"),
                rs.getString("season_name"),
                rs.getString("difficulty"),
                rs.getInt("points"),
                rs.getInt("stamp_count"),
                instant(rs, "completed_at"),
                rs.getString("status"),
                rs.getInt("face_count"),
                rs.getBoolean("photo_hidden")),
        page,
        size,
        groupId);
  }

  /** BR-06: trống khi lượt không thuộc nhóm, nhóm đã xóa hoặc ảnh đã ẩn. */
  public Optional<String> completionPhotoKey(long groupId, long completionId) {
    return jdbc
        .queryForList(
            """
            SELECT c.back_photo_url FROM mission_completion c
            JOIN player_group g ON g.id = c.group_id AND NOT g.deleted
            WHERE c.id = ? AND c.group_id = ? AND NOT c.photo_hidden
            """,
            String.class,
            completionId,
            groupId)
        .stream()
        .findFirst();
  }
}
