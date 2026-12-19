package vn.gotogether.proposals.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.proposals.dto.request.ProposalQueueFilter;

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
      long cityId,
      String title,
      String cityName,
      String senderName,
      Instant sentAt,
      String status,
      int resubmitCount,
      String viewerName) {}

  /** Tên nhiệm vụ hoặc đề xuất để so trùng. */
  public record Title(long cityId, String title, Long proposalId) {}

  public long count(ProposalQueueFilter filter) {
    List<Object> args = new ArrayList<>();
    String sql = "SELECT count(*) " + FROM + where(filter, args);
    Long n = jdbc.queryForObject(sql, Long.class, args.toArray());
    return n == null ? 0 : n;
  }

  /** Cũ nhất trên cùng. {@code adminId} là người đang xem bảng, không tự báo mình (BR-03). */
  public List<Row> search(ProposalQueueFilter filter, long adminId, int limit, long offset) {
    List<Object> args = new ArrayList<>();
    args.add(adminId);
    String where = where(filter, args);
    args.add(limit);
    args.add(offset);
    String sql =
        """
        SELECT p.id, p.city_id, p.title, c.name AS city_name,
               coalesce(u.display_name, u.username) AS sender_name, h.sent_at, p.status,
               h.resubmits,
               (SELECT a.full_name FROM admin_account a
                WHERE a.id = p.reviewing_admin_id AND a.id <> ?) AS viewer_name
        """
            + FROM
            + where
            + " ORDER BY h.sent_at, p.id LIMIT ? OFFSET ?";
    return jdbc.query(
        sql,
        (rs, i) ->
            new Row(
                rs.getLong("id"),
                rs.getLong("city_id"),
                rs.getString("title"),
                rs.getString("city_name"),
                rs.getString("sender_name"),
                rs.getTimestamp("sent_at").toInstant(),
                rs.getString("status"),
                rs.getInt("resubmits"),
                rs.getString("viewer_name")),
        args.toArray());
  }

  /** Nhiệm vụ trong kho và đề xuất chưa bị từ chối, đã rút của các thành phố. */
  public List<Title> titles(Collection<Long> cityIds) {
    if (cityIds.isEmpty()) {
      return List.of();
    }
    String in = String.join(",", Collections.nCopies(cityIds.size(), "?"));
    List<Object> args = new ArrayList<>(cityIds);
    args.addAll(cityIds);
    return jdbc.query(
        "SELECT city_id, title, proposal_id FROM mission WHERE NOT deleted AND city_id IN ("
            + in
            + ") UNION ALL SELECT city_id, title, id FROM mission_proposal WHERE NOT deleted"
            + " AND status NOT IN ('REJECTED', 'WITHDRAWN') AND city_id IN ("
            + in
            + ")",
        (rs, i) ->
            new Title(
                rs.getLong("city_id"),
                rs.getString("title"),
                rs.getObject("proposal_id") == null ? null : rs.getLong("proposal_id")),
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
      // Tìm theo tên đề xuất hoặc người gửi; ký tự % _ tìm đúng nghĩa đen
      String like = "%" + f.keyword().replaceAll("([\\\\%_])", "\\\\$1") + "%";
      sql.append(" AND (p.title ILIKE ? OR u.display_name ILIKE ? OR u.username ILIKE ?)");
      Collections.addAll(args, like, like, like);
    }
    return sql.toString();
  }
}
