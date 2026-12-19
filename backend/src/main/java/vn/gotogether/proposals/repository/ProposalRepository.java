package vn.gotogether.proposals.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Bảng {@code mission_proposal} và lịch sử trạng thái (APP-29). */
@Repository
@RequiredArgsConstructor
public class ProposalRepository {

  private final JdbcTemplate jdbc;

  public record ProposalRow(
      long id,
      String title,
      String description,
      long cityId,
      String locationType,
      Double latitude,
      Double longitude,
      String address,
      String difficulty,
      boolean showName,
      String status,
      String reviewerNote) {}

  /** Nội dung ghi xuống; {@code latitude}, {@code longitude}, {@code address} null khi tự do. */
  public record Content(
      long cityId,
      String title,
      String description,
      String locationType,
      Double latitude,
      Double longitude,
      String address,
      String difficulty,
      boolean showName) {}

  /** Khóa theo người gửi tới hết giao dịch: bấm hai lần không lách được giới hạn và BR-10. */
  public void lockUser(long userId) {
    jdbc.query("SELECT pg_advisory_xact_lock(29, ?)", rs -> {}, Math.toIntExact(userId));
  }

  /** BR-06: đề xuất đã rút, đã xóa vẫn tính; gửi lại không đổi {@code submitted_at}. */
  public int countSubmittedSince(long userId, Instant from) {
    Integer n =
        jdbc.queryForObject(
            "SELECT count(*) FROM mission_proposal WHERE user_id = ? AND submitted_at >= ?",
            Integer.class,
            userId,
            Timestamp.from(from));
    return n == null ? 0 : n;
  }

  /** BR-10: tên so không phân biệt hoa thường, bỏ dấu cách thừa. */
  public boolean hasOpenDuplicate(long userId, long cityId, String title, Long excludeId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            """
            SELECT EXISTS (
                SELECT 1 FROM mission_proposal
                WHERE user_id = ? AND city_id = ? AND NOT deleted
                  AND status IN ('SUBMITTED', 'NEEDS_INFO', 'APPROVED', 'SCHEDULED')
                  AND lower(regexp_replace(btrim(title), '\\s+', ' ', 'g')) = lower(?)
                  AND id <> ?)
            """,
            Boolean.class,
            userId,
            cityId,
            title,
            excludeId == null ? 0L : excludeId));
  }

  public Optional<ProposalRow> find(long userId, long id) {
    return jdbc
        .query(
            "SELECT * FROM mission_proposal WHERE id = ? AND user_id = ? AND NOT deleted",
            (rs, i) ->
                new ProposalRow(
                    rs.getLong("id"),
                    rs.getString("title"),
                    rs.getString("description"),
                    rs.getLong("city_id"),
                    rs.getString("location_type"),
                    rs.getObject("latitude") == null ? null : rs.getDouble("latitude"),
                    rs.getObject("longitude") == null ? null : rs.getDouble("longitude"),
                    rs.getString("address"),
                    rs.getString("suggested_difficulty"),
                    rs.getBoolean("show_name"),
                    rs.getString("status"),
                    rs.getString("reviewer_note")),
            id,
            userId)
        .stream()
        .findFirst();
  }

  public long insert(long userId, Content c, Instant now) {
    Long id =
        jdbc.queryForObject(
            """
            INSERT INTO mission_proposal
                (user_id, city_id, title, description, location_type, latitude, longitude,
                 address, suggested_difficulty, show_name, submitted_at, created_by)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id
            """,
            Long.class,
            userId,
            c.cityId(),
            c.title(),
            c.description(),
            c.locationType(),
            c.latitude(),
            c.longitude(),
            c.address(),
            c.difficulty(),
            c.showName(),
            Timestamp.from(now),
            String.valueOf(userId));
    return id == null ? 0 : id;
  }

  /** A1: nội dung mới, trạng thái về "Đã gửi". */
  public void resubmit(long id, long userId, Content c, Instant now) {
    jdbc.update(
        """
        UPDATE mission_proposal
        SET city_id = ?, title = ?, description = ?, location_type = ?, latitude = ?,
            longitude = ?, address = ?, suggested_difficulty = ?, show_name = ?,
            status = 'SUBMITTED', reviewing_admin_id = NULL, reviewing_since = NULL,
            updated_at = ?, updated_by = ?
        WHERE id = ?
        """,
        c.cityId(),
        c.title(),
        c.description(),
        c.locationType(),
        c.latitude(),
        c.longitude(),
        c.address(),
        c.difficulty(),
        c.showName(),
        Timestamp.from(now),
        String.valueOf(userId),
        id);
  }

  public void addHistory(long proposalId, String from, long userId, Instant now) {
    jdbc.update(
        "INSERT INTO mission_proposal_history"
            + " (proposal_id, from_status, to_status, actor_type, actor_id, occurred_at)"
            + " VALUES (?, ?, 'SUBMITTED', 'USER', ?, ?)",
        proposalId,
        from,
        String.valueOf(userId),
        Timestamp.from(now));
  }
}
