package vn.gotogether.moderation.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserCompletionRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserConsentRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserGroupRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserProposalRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserReportRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserStampRow;
import vn.gotogether.moderation.dto.response.AdminUserHistory.UserViolationRow;
import vn.gotogether.moderation.dto.response.AdminUserRow;
import vn.gotogether.shared.persistence.SearchText;

/** Tìm người dùng và lịch sử của một người (ADM-16). */
@Repository
@RequiredArgsConstructor
public class AdminUserRepository {

  // BR-04, QĐ-82: đã xóa hoặc hết hạn chờ xóa thì không tra cứu được
  static final String VISIBLE =
      """
      u.status <> 'DELETED' AND NOT (u.status = 'PENDING_DELETION' AND EXISTS (
          SELECT 1 FROM account_deletion_request d
          WHERE d.user_id = u.id AND d.status = 'PENDING' AND d.purge_after <= ?))
      """;

  private final JdbcTemplate jdbc;

  /** Một trang (bắt đầu từ 1) kèm tổng số dòng. */
  public record Slice<T>(List<T> items, long total) {}

  public record LastLock(String reason, Instant at) {}

  /**
   * Từ khóa trống thì liệt kê mọi người, mới tham gia đứng đầu (ADM-16 AT-05).
   *
   * @param accountId id lấy từ mã tài khoản, {@code null} khi từ khóa không phải mã
   * @param email email chuẩn hóa, {@code null} khi từ khóa không phải email
   */
  public Slice<AdminUserRow> search(
      String keyword, Long accountId, String email, Instant now, int page, int size) {
    String like = SearchText.contains(keyword);
    return page(
        "SELECT u.id, u.username, u.display_name, u.email, c.name AS city_name, u.created_at,"
            + " u.status, count(*) OVER() AS total"
            + " FROM app_user u LEFT JOIN city c ON c.id = u.main_city_id WHERE "
            + VISIBLE
            + " AND (? OR u.id = ? OR u.email_normalized = ?"
            + "   OR (?::text IS NULL AND (unaccent(u.username) ILIKE unaccent(?)"
            + "     OR unaccent(u.display_name) ILIKE unaccent(?))))"
            + " ORDER BY (u.username = lower(?)) IS TRUE DESC,"
            // Từ khóa có dấu: tên khớp đúng dấu đứng trước tên chỉ khớp khi bỏ dấu (ADM-16 AT-07)
            + " (?::text <> unaccent(?) AND normalize(u.display_name) ILIKE ?) IS TRUE DESC,"
            + " u.created_at DESC, u.id DESC",
        (rs, i) ->
            new AdminUserRow(
                rs.getLong("id"),
                code(rs.getLong("id")),
                rs.getString("username"),
                rs.getString("display_name"),
                rs.getString("email"),
                rs.getString("city_name"),
                instant(rs, "created_at"),
                rs.getString("status")),
        page,
        size,
        Timestamp.from(now),
        keyword.isEmpty(),
        accountId,
        email,
        email,
        like,
        like,
        keyword,
        like,
        like,
        like);
  }

  /** Mã tài khoản hiện ở APP-43 (BR-05). */
  public static String code(long userId) {
    return "GT-%06d".formatted(userId);
  }

  public Optional<String> cityName(Long cityId) {
    return jdbc.queryForList("SELECT name FROM city WHERE id = ?", String.class, cityId).stream()
        .findFirst();
  }

  public Optional<LastLock> lastLock(long userId) {
    return jdbc
        .query(
            "SELECT note, occurred_at FROM moderation_action WHERE target_type = 'USER'"
                + " AND target_id = ? AND action = 'LOCK_ACCOUNT' ORDER BY id DESC LIMIT 1",
            (rs, i) -> new LastLock(rs.getString("note"), instant(rs, "occurred_at")),
            userId)
        .stream()
        .findFirst();
  }

  /** Báo cáo gửi từ APP-43 của đúng người này (A2). */
  public boolean hasReport(long userId, long reportId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM moderation_item"
                + " WHERE id = ? AND reporter_user_id = ? AND category IS NOT NULL)",
            Boolean.class,
            reportId,
            userId));
  }

  public Slice<UserGroupRow> groups(long userId, int page, int size) {
    return page(
        """
        SELECT g.id, g.name, c.name AS city_name, m.role, m.joined_at, m.left_at,
               count(*) OVER() AS total
        FROM group_member m
        JOIN player_group g ON g.id = m.group_id
        JOIN city c ON c.id = m.city_id
        WHERE m.user_id = ?
        ORDER BY (m.left_at IS NULL) DESC, c.name, m.joined_at DESC, m.id DESC
        """,
        (rs, i) ->
            new UserGroupRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getString("city_name"),
                rs.getString("role"),
                instant(rs, "joined_at"),
                instant(rs, "left_at")),
        page,
        size,
        userId);
  }

  public Slice<UserCompletionRow> completions(long userId, int page, int size) {
    return page(
        """
        SELECT c.id, m.code, m.title, g.name AS group_name, c.points, c.completed_at, c.status,
               count(*) OVER() AS total
        FROM completion_participant p
        JOIN mission_completion c ON c.id = p.completion_id
        JOIN mission m ON m.id = c.mission_id
        JOIN player_group g ON g.id = c.group_id
        WHERE p.user_id = ?
        ORDER BY c.completed_at DESC, c.id DESC
        """,
        (rs, i) ->
            new UserCompletionRow(
                rs.getLong("id"),
                rs.getString("code"),
                rs.getString("title"),
                rs.getString("group_name"),
                rs.getInt("points"),
                instant(rs, "completed_at"),
                rs.getString("status")),
        page,
        size,
        userId);
  }

  public Slice<UserStampRow> stamps(long userId, int page, int size) {
    return page(
        """
        SELECT t.id, m.title, c.name AS city_name, s.name AS season_name, t.group_name_snapshot,
               t.awarded_at, t.status, count(*) OVER() AS total
        FROM stamp t
        JOIN mission m ON m.id = t.mission_id
        JOIN city c ON c.id = t.city_id
        JOIN season s ON s.id = t.season_id
        WHERE t.user_id = ?
        ORDER BY t.awarded_at DESC, t.id DESC
        """,
        (rs, i) ->
            new UserStampRow(
                rs.getLong("id"),
                rs.getString("title"),
                rs.getString("city_name"),
                rs.getString("season_name"),
                rs.getString("group_name_snapshot"),
                instant(rs, "awarded_at"),
                rs.getString("status")),
        page,
        size,
        userId);
  }

  public Slice<UserProposalRow> proposals(long userId, int page, int size) {
    return page(
        """
        SELECT p.id, p.title, c.name AS city_name, p.submitted_at, p.status,
               count(*) OVER() AS total
        FROM mission_proposal p JOIN city c ON c.id = p.city_id
        WHERE p.user_id = ? AND NOT p.deleted
        ORDER BY p.submitted_at DESC, p.id DESC
        """,
        (rs, i) ->
            new UserProposalRow(
                rs.getLong("id"),
                rs.getString("title"),
                rs.getString("city_name"),
                instant(rs, "submitted_at"),
                rs.getString("status")),
        page,
        size,
        userId);
  }

  public Slice<UserReportRow> reports(long userId, int page, int size) {
    return page(
        """
        SELECT i.id, i.queue, i.category, i.description, i.created_at, i.status,
               count(*) OVER() AS total
        FROM moderation_item i WHERE i.reporter_user_id = ? AND i.category IS NOT NULL
        ORDER BY i.created_at DESC, i.id DESC
        """,
        (rs, i) ->
            new UserReportRow(
                rs.getLong("id"),
                rs.getString("queue"),
                rs.getString("category"),
                rs.getString("description"),
                instant(rs, "created_at"),
                rs.getString("status")),
        page,
        size,
        userId);
  }

  public Slice<UserViolationRow> violations(long userId, int page, int size) {
    return page(
        """
        SELECT a.id, a.action, m.title, a.note, ad.full_name, a.occurred_at,
               count(*) OVER() AS total
        FROM moderation_action a
        JOIN admin_account ad ON ad.id = a.admin_id
        LEFT JOIN mission_completion c ON a.target_type = 'COMPLETION' AND c.id = a.target_id
        LEFT JOIN mission m ON m.id = c.mission_id
        WHERE (a.target_type = 'USER' AND a.target_id = ?)
           OR (c.submitted_by = ? AND a.action IN ('HIDE_PHOTO', 'CANCEL_COMPLETION'))
        ORDER BY a.occurred_at DESC, a.id DESC
        """,
        (rs, i) ->
            new UserViolationRow(
                rs.getLong("id"),
                rs.getString("action"),
                rs.getString("title"),
                rs.getString("note"),
                rs.getString("full_name"),
                instant(rs, "occurred_at")),
        page,
        size,
        userId,
        userId);
  }

  public Slice<UserConsentRow> consents(long userId, int page, int size) {
    return page(
        """
        SELECT uc.id, v.doc_type, v.version_no || '.' || v.version_minor AS version, uc.source, uc.consented_at,
               count(*) OVER() AS total
        FROM user_consent uc JOIN legal_document_version v ON v.id = uc.document_version_id
        WHERE uc.user_id = ?
        ORDER BY uc.consented_at DESC, uc.id DESC
        """,
        (rs, i) ->
            new UserConsentRow(
                rs.getLong("id"),
                rs.getString("doc_type"),
                rs.getString("version"),
                rs.getString("source"),
                instant(rs, "consented_at")),
        page,
        size,
        userId);
  }

  /** Câu lệnh phải có cột {@code total}; trang vượt quá thì trả rỗng. */
  private <T> Slice<T> page(String sql, RowMapper<T> mapper, int page, int size, Object... args) {
    return page(jdbc, sql, mapper, page, size, args);
  }

  static <T> Slice<T> page(
      JdbcTemplate jdbc, String sql, RowMapper<T> mapper, int page, int size, Object... args) {
    List<Object> all = new ArrayList<>(Arrays.asList(args));
    all.add(size);
    all.add((long) (page - 1) * size);
    long[] total = {0};
    List<T> items =
        jdbc.query(
            sql + " LIMIT ? OFFSET ?",
            (rs, i) -> {
              total[0] = rs.getLong("total");
              return mapper.mapRow(rs, i);
            },
            all.toArray());
    return new Slice<>(items, total[0]);
  }

  static Instant instant(ResultSet rs, String column) throws SQLException {
    Timestamp t = rs.getTimestamp(column);
    return t == null ? null : t.toInstant();
  }
}
