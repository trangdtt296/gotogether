package vn.gotogether.moderation.repository;

import static vn.gotogether.moderation.repository.AdminUserRepository.instant;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.moderation.dto.response.DataExportRow;
import vn.gotogether.moderation.repository.AdminUserRepository.Slice;

/** Yêu cầu bản sao dữ liệu cá nhân (ADM-16 luồng chính 4, ADM-24 A2). */
@Repository
@RequiredArgsConstructor
public class DataExportRepository {

  private final JdbcTemplate jdbc;

  public record ProposalContent(
      String title, String description, String cityName, Instant submittedAt, String status) {}

  /** Đang chờ thì hạn gần nhất ở đầu; xem tất cả thì phần đã gửi nằm sau, mới nhất trước. */
  public Slice<DataExportRow> search(boolean pendingOnly, Instant now, int page, int size) {
    return AdminUserRepository.page(
        jdbc,
        """
        SELECT r.id, r.user_id, u.username, u.display_name, u.email, r.requested_at, r.due_at,
               r.status, r.ready_at, r.expires_at, a.full_name, count(*) OVER() AS total
        FROM data_export_request r
        JOIN app_user u ON u.id = r.user_id
        LEFT JOIN admin_account a ON a.id = r.sent_by_admin_id
        WHERE (NOT ? OR r.status = 'PENDING') AND
        """
            + AdminUserRepository.VISIBLE
            + """
        ORDER BY (r.status = 'PENDING') DESC,
                 CASE WHEN r.status = 'PENDING' THEN r.due_at END, r.ready_at DESC, r.id
        """,
        (rs, i) -> {
          boolean pending = "PENDING".equals(rs.getString("status"));
          Instant expiresAt = instant(rs, "expires_at");
          return new DataExportRow(
              rs.getLong("id"),
              rs.getLong("user_id"),
              AdminUserRepository.code(rs.getLong("user_id")),
              rs.getString("username"),
              rs.getString("display_name"),
              rs.getString("email"),
              instant(rs, "requested_at"),
              instant(rs, "due_at"),
              pending && now.isAfter(instant(rs, "due_at")),
              pending ? "PENDING" : now.isBefore(expiresAt) ? "SENT" : "EXPIRED",
              instant(rs, "ready_at"),
              expiresAt,
              rs.getString("full_name"));
        },
        page,
        size,
        pendingOnly,
        Timestamp.from(now));
  }

  /**
   * Chuyển yêu cầu đang chờ sang đã gửi. Hai admin bấm cùng lúc thì chỉ một người được.
   *
   * @return tài khoản đã yêu cầu; rỗng khi yêu cầu không còn chờ
   */
  public Optional<Long> markSent(
      long id, String tokenHash, long adminId, Instant now, Instant expiresAt) {
    return jdbc
        .queryForList(
            "UPDATE data_export_request SET status = 'READY', token_hash = ?,"
                + " sent_by_admin_id = ?, ready_at = ?, expires_at = ?"
                + " WHERE id = ? AND status = 'PENDING' RETURNING user_id",
            Long.class,
            tokenHash,
            adminId,
            Timestamp.from(now),
            Timestamp.from(expiresAt),
            id)
        .stream()
        .findFirst();
  }

  /** Tài khoản của link còn hạn (ADM-24 BR-09). */
  public Optional<Long> findByToken(String tokenHash, Instant now) {
    return jdbc
        .queryForList(
            "SELECT user_id FROM data_export_request"
                + " WHERE token_hash = ? AND status = 'READY' AND expires_at > ?",
            Long.class,
            tokenHash,
            Timestamp.from(now))
        .stream()
        .findFirst();
  }

  public List<ProposalContent> proposals(long userId) {
    return jdbc.query(
        """
        SELECT p.title, p.description, c.name, p.submitted_at, p.status
        FROM mission_proposal p JOIN city c ON c.id = p.city_id
        WHERE p.user_id = ? AND NOT p.deleted
        ORDER BY p.submitted_at DESC, p.id DESC
        """,
        (rs, i) ->
            new ProposalContent(
                rs.getString("title"),
                rs.getString("description"),
                rs.getString("name"),
                instant(rs, "submitted_at"),
                rs.getString("status")),
        userId);
  }
}
