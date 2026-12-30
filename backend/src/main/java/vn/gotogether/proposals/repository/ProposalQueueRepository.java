package vn.gotogether.proposals.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.proposals.dto.request.ProposalQueueFilter;
import vn.gotogether.shared.persistence.SearchText;

/** Truy vấn đọc cho hàng chờ đề xuất (ADM-06). */
@Repository
@RequiredArgsConstructor
public class ProposalQueueRepository {

  // Gửi lại không đổi submitted_at (giới hạn tuần), nên thời điểm và số lần gửi lại lấy từ lịch sử.
  // BR-02: đề xuất đã rút không hiện.
  private static final String FROM =
      """
      FROM mission_proposal p
      JOIN city c ON c.id = p.city_id
      JOIN app_user u ON u.id = p.user_id
      CROSS JOIN LATERAL (
          SELECT coalesce(max(occurred_at), p.submitted_at) AS sent_at,
                 count(*) FILTER (WHERE from_status = 'NEEDS_INFO') AS resubmits
          FROM mission_proposal_history
          WHERE proposal_id = p.id AND to_status = 'SUBMITTED') h
      WHERE NOT p.deleted AND p.status <> 'WITHDRAWN'
      """;

  private final JdbcTemplate jdbc;

  public record Row(
      long id,
      String title,
      String cityName,
      String senderName,
      Instant sentAt,
      String status,
      int resubmitCount,
      String viewerName) {}

  public long count(ProposalQueueFilter filter) {
    List<Object> args = new ArrayList<>();
    String sql = "SELECT count(*) " + FROM + where(filter, args);
    Long n = jdbc.queryForObject(sql, Long.class, args.toArray());
    return n == null ? 0 : n;
  }

  /** Cũ nhất trên cùng. {@code adminId} là người đang xem bảng, không tự báo mình (BR-03). */
  public List<Row> search(
      ProposalQueueFilter filter, long adminId, Instant holdAfter, int limit, long offset) {
    List<Object> args = new ArrayList<>();
    args.add(adminId);
    args.add(Timestamp.from(holdAfter));
    String where = where(filter, args);
    args.add(limit);
    args.add(offset);
    String sql =
        """
        SELECT p.id, p.title, c.name AS city_name,
               coalesce(u.display_name, u.username) AS sender_name, h.sent_at, p.status,
               h.resubmits,
               (SELECT a.full_name FROM admin_account a
                WHERE a.id = p.reviewing_admin_id AND a.id <> ?
                  AND p.reviewing_since > ?) AS viewer_name
        """
            + FROM
            + where
            + " ORDER BY h.sent_at, p.id LIMIT ? OFFSET ?";
    return jdbc.query(
        sql,
        (rs, i) ->
            new Row(
                rs.getLong("id"),
                rs.getString("title"),
                rs.getString("city_name"),
                rs.getString("sender_name"),
                rs.getTimestamp("sent_at").toInstant(),
                rs.getString("status"),
                rs.getInt("resubmits"),
                rs.getString("viewer_name")),
        args.toArray());
  }

  private static String where(ProposalQueueFilter f, List<Object> args) {
    StringBuilder sql = new StringBuilder();
    if (f.status() != null) {
      sql.append(" AND p.status = ?");
      args.add(f.status());
    }
    if (f.cityId() != null) {
      sql.append(" AND p.city_id = ?");
      args.add(f.cityId());
    }
    if (f.from() != null) {
      sql.append(" AND h.sent_at >= ?");
      args.add(Timestamp.from(f.from()));
    }
    if (f.before() != null) {
      sql.append(" AND h.sent_at < ?");
      args.add(Timestamp.from(f.before()));
    }
    if (f.keyword() != null) {
      // Tìm theo tên đề xuất hoặc người gửi
      String like = SearchText.contains(f.keyword());
      sql.append(" AND (")
          .append(SearchText.matches("p.title", f.keyword()))
          .append(" OR ")
          .append(SearchText.matches("u.display_name", f.keyword()))
          .append(" OR ")
          .append(SearchText.matches("u.username", f.keyword()))
          .append(")");
      Collections.addAll(args, like, like, like);
    }
    return sql.toString();
  }
}
