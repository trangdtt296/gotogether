package vn.gotogether.proposals.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.Collections;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.proposals.dto.response.ProposalReviewResponse;

/** Truy vấn cho màn duyệt đề xuất (ADM-07) và đồng bộ lịch (ADM-05). */
@Repository
@RequiredArgsConstructor
public class ProposalReviewRepository {

  private final JdbcTemplate jdbc;

  public record Locked(
      long id,
      long userId,
      long cityId,
      String title,
      String description,
      boolean free,
      Double latitude,
      Double longitude,
      String address,
      String difficulty,
      boolean showName,
      String status,
      String decidedBy,
      Long holderId) {}

  public record Linked(long proposalId, long userId, String title, String status) {}

  /** {@code adminId} là người đang xem, không tự báo mình. */
  public Optional<ProposalReviewResponse> find(long id, long adminId, Instant holdAfter) {
    return jdbc
        .query(
            """
            SELECT p.*, c.name AS city_name, coalesce(u.display_name, u.username) AS sender_name,
                   (SELECT count(*) FROM mission_proposal a
                    WHERE a.user_id = p.user_id AND NOT a.deleted
                      AND a.status IN ('APPROVED', 'SCHEDULED')) AS approved_count,
                   (SELECT coalesce(max(h.occurred_at), p.submitted_at)
                    FROM mission_proposal_history h
                    WHERE h.proposal_id = p.id AND h.to_status = 'SUBMITTED') AS sent_at,
                   (SELECT count(*) FROM mission_proposal_history h
                    WHERE h.proposal_id = p.id AND h.from_status = 'NEEDS_INFO'
                      AND h.to_status = 'SUBMITTED') AS resubmits,
                   (SELECT x.full_name FROM admin_account x
                    WHERE x.id = p.reviewing_admin_id AND x.id <> ?
                      AND p.reviewing_since > ?) AS viewer_name
            FROM mission_proposal p
            JOIN city c ON c.id = p.city_id
            JOIN app_user u ON u.id = p.user_id
            WHERE p.id = ? AND NOT p.deleted AND p.status <> 'WITHDRAWN'
            """,
            (rs, i) ->
                new ProposalReviewResponse(
                    rs.getLong("id"),
                    rs.getString("title"),
                    rs.getString("description"),
                    rs.getString("status"),
                    rs.getTimestamp("sent_at").toInstant(),
                    rs.getLong("city_id"),
                    rs.getString("city_name"),
                    "CITY_FREE".equals(rs.getString("location_type")),
                    rs.getString("address"),
                    rs.getObject("latitude") == null ? null : rs.getDouble("latitude"),
                    rs.getObject("longitude") == null ? null : rs.getDouble("longitude"),
                    rs.getString("suggested_difficulty"),
                    rs.getBoolean("show_name"),
                    rs.getString("sender_name"),
                    rs.getInt("approved_count"),
                    rs.getInt("resubmits"),
                    rs.getString("reviewer_note"),
                    rs.getString("viewer_name"),
                    rs.getObject("mission_id") == null ? null : rs.getLong("mission_id")),
            adminId,
            Timestamp.from(holdAfter),
            id)
        .stream()
        .findFirst();
  }

  /**
   * Khóa dòng tới hết giao dịch. {@code holderId} là người khác đang giữ (đánh dấu còn hạn), không
   * có thì {@code null}. Đề xuất đã rút vẫn trả về để báo MSG-A07-02.
   */
  public Optional<Locked> lock(long id, long adminId, Instant holdAfter) {
    return jdbc
        .query(
            """
            SELECT p.*, CASE WHEN p.reviewing_admin_id <> ? AND p.reviewing_since > ?
                             THEN p.reviewing_admin_id END AS holder_id
            FROM mission_proposal p WHERE p.id = ? AND NOT p.deleted FOR UPDATE
            """,
            (rs, i) ->
                new Locked(
                    rs.getLong("id"),
                    rs.getLong("user_id"),
                    rs.getLong("city_id"),
                    rs.getString("title"),
                    rs.getString("description"),
                    "CITY_FREE".equals(rs.getString("location_type")),
                    rs.getObject("latitude") == null ? null : rs.getDouble("latitude"),
                    rs.getObject("longitude") == null ? null : rs.getDouble("longitude"),
                    rs.getString("address"),
                    rs.getString("suggested_difficulty"),
                    rs.getBoolean("show_name"),
                    rs.getString("status"),
                    rs.getString("decided_by"),
                    rs.getObject("holder_id") == null ? null : rs.getLong("holder_id")),
            adminId,
            Timestamp.from(holdAfter),
            id)
        .stream()
        .findFirst();
  }

  public String adminName(String adminId) {
    return jdbc
        .queryForList(
            "SELECT full_name FROM admin_account WHERE id = ?",
            String.class,
            Long.parseLong(adminId))
        .stream()
        .findFirst()
        .orElse("Người khác");
  }

  /** Giữ hoặc gia hạn đánh dấu, trừ khi người khác đang giữ còn hạn. */
  public void hold(long id, long adminId, Instant now, Instant holdAfter) {
    jdbc.update(
        """
        UPDATE mission_proposal SET reviewing_admin_id = ?, reviewing_since = ?
        WHERE id = ? AND status = 'SUBMITTED'
          AND (reviewing_admin_id IS NULL OR reviewing_admin_id = ? OR reviewing_since <= ?)
        """,
        adminId,
        Timestamp.from(now),
        id,
        adminId,
        Timestamp.from(holdAfter));
  }

  public void release(long id, long adminId) {
    jdbc.update(
        "UPDATE mission_proposal SET reviewing_admin_id = NULL, reviewing_since = NULL"
            + " WHERE id = ? AND reviewing_admin_id = ?",
        id,
        adminId);
  }

  public void decide(
      long id, String status, String note, Long missionId, String adminId, Instant now) {
    jdbc.update(
        """
        UPDATE mission_proposal
        SET status = ?, reviewer_note = ?, mission_id = ?, decided_at = ?, decided_by = ?,
            reviewing_admin_id = NULL, reviewing_since = NULL, updated_at = ?, updated_by = ?
        WHERE id = ?
        """,
        status,
        note,
        missionId,
        Timestamp.from(now),
        adminId,
        Timestamp.from(now),
        adminId,
        id);
  }

  public void addHistory(
      long id, String from, String to, String note, String actorType, String actorId, Instant now) {
    jdbc.update(
        "INSERT INTO mission_proposal_history"
            + " (proposal_id, from_status, to_status, note, actor_type, actor_id, occurred_at)"
            + " VALUES (?, ?, ?, ?, ?, ?, ?)",
        id,
        from,
        to,
        note,
        actorType,
        actorId,
        Timestamp.from(now));
  }

  /**
   * Đề xuất gốc có trạng thái lệch với lịch: Đã duyệt nhưng đã xếp, hoặc Đã lên lịch nhưng đã gỡ
   * hết.
   */
  public List<Linked> outOfSync(Collection<Long> missionIds) {
    String in = String.join(",", Collections.nCopies(missionIds.size(), "?"));
    return jdbc.query(
        """
        SELECT p.id, p.user_id, p.title,
               CASE WHEN p.status = 'APPROVED' THEN 'SCHEDULED' ELSE 'APPROVED' END AS next_status
        FROM mission_proposal p
        WHERE NOT p.deleted AND p.mission_id IN (%s)
          AND (p.status = 'APPROVED') =
              EXISTS (SELECT 1 FROM mission_schedule ms WHERE ms.mission_id = p.mission_id)
          AND p.status IN ('APPROVED', 'SCHEDULED')
        """
            .formatted(in),
        (rs, i) ->
            new Linked(
                rs.getLong("id"),
                rs.getLong("user_id"),
                rs.getString("title"),
                rs.getString("next_status")),
        missionIds.toArray());
  }

  public void setStatus(long id, String status, Instant now) {
    jdbc.update(
        "UPDATE mission_proposal SET status = ?, updated_at = ?, updated_by = 'system' WHERE id = ?",
        status,
        Timestamp.from(now),
        id);
  }
}
