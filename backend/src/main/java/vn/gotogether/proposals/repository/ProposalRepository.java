package vn.gotogether.proposals.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.proposals.dto.response.MyProposalList.Item;
import vn.gotogether.proposals.dto.response.ProposalDetailResponse;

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

  /** APP-31: đề xuất đã rút coi như đã xóa; tuần phát hành lấy lịch mới nhất của nhiệm vụ. */
  public List<Item> listMine(long userId) {
    return jdbc.query(
        """
        SELECT p.id, p.title, p.status, p.submitted_at, p.reviewer_note, s.city_name, s.week_no
        FROM mission_proposal p
        LEFT JOIN LATERAL (
            SELECT c.name AS city_name, w.week_no
            FROM mission_schedule ms
            JOIN season_week w ON w.id = ms.season_week_id
            JOIN city c ON c.id = ms.city_id
            WHERE p.status = 'SCHEDULED' AND ms.mission_id = p.mission_id
            ORDER BY w.start_at DESC
            LIMIT 1) s ON TRUE
        WHERE p.user_id = ? AND NOT p.deleted AND p.status <> 'WITHDRAWN'
        ORDER BY p.submitted_at DESC, p.id DESC
        """,
        (rs, i) ->
            new Item(
                rs.getLong("id"),
                rs.getString("title"),
                rs.getString("status"),
                rs.getTimestamp("submitted_at").toInstant(),
                rs.getString("reviewer_note"),
                rs.getString("city_name"),
                rs.getObject("week_no") == null ? null : rs.getInt("week_no")),
        userId);
  }

  /** APP-44. Nhiệm vụ "đã mở" khi tuần đã bắt đầu và mùa đã công bố, như điều kiện của APP-09. */
  public Optional<ProposalDetailResponse> detail(long userId, long id, Instant now) {
    return jdbc
        .query(
            """
            SELECT p.*, c.name AS city_name, s.week_no, o.mission_id AS open_mission_id
            FROM mission_proposal p
            JOIN city c ON c.id = p.city_id
            LEFT JOIN LATERAL (
                SELECT w.week_no
                FROM mission_schedule ms
                JOIN season_week w ON w.id = ms.season_week_id
                WHERE p.status = 'SCHEDULED' AND ms.mission_id = p.mission_id
                ORDER BY w.start_at DESC
                LIMIT 1) s ON TRUE
            LEFT JOIN LATERAL (
                SELECT m.id AS mission_id
                FROM mission m
                JOIN mission_schedule ms ON ms.mission_id = m.id AND ms.slot <> 'SECRET'
                JOIN season_week w ON w.id = ms.season_week_id AND w.start_at <= ?
                JOIN season se ON se.id = w.season_id AND NOT se.deleted
                    AND se.published_at IS NOT NULL
                WHERE p.status = 'SCHEDULED' AND m.id = p.mission_id AND NOT m.deleted
                LIMIT 1) o ON TRUE
            WHERE p.id = ? AND p.user_id = ? AND NOT p.deleted AND p.status <> 'WITHDRAWN'
            """,
            (rs, i) -> {
              String status = rs.getString("status");
              boolean noted = "NEEDS_INFO".equals(status) || "REJECTED".equals(status);
              return new ProposalDetailResponse(
                  rs.getLong("id"),
                  rs.getString("title"),
                  rs.getString("description"),
                  status,
                  rs.getTimestamp("submitted_at").toInstant(),
                  rs.getString("city_name"),
                  "CITY_FREE".equals(rs.getString("location_type")),
                  rs.getString("address"),
                  rs.getObject("latitude") == null ? null : rs.getDouble("latitude"),
                  rs.getObject("longitude") == null ? null : rs.getDouble("longitude"),
                  rs.getBoolean("show_name"),
                  noted ? rs.getString("reviewer_note") : null,
                  rs.getObject("week_no") == null ? null : rs.getInt("week_no"),
                  rs.getObject("open_mission_id") == null ? null : rs.getLong("open_mission_id"));
            },
            Timestamp.from(now),
            id,
            userId)
        .stream()
        .findFirst();
  }

  /** A3: rút là xóa với người gửi, vẫn giữ dòng để tính giới hạn tuần. */
  public void withdraw(long id, long userId, Instant now) {
    jdbc.update(
        "UPDATE mission_proposal SET status = 'WITHDRAWN', updated_at = ?, updated_by = ?"
            + " WHERE id = ?",
        Timestamp.from(now),
        String.valueOf(userId),
        id);
  }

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

  public void addHistory(long proposalId, String from, String to, long userId, Instant now) {
    jdbc.update(
        "INSERT INTO mission_proposal_history"
            + " (proposal_id, from_status, to_status, actor_type, actor_id, occurred_at)"
            + " VALUES (?, ?, ?, 'USER', ?, ?)",
        proposalId,
        from,
        to,
        String.valueOf(userId),
        Timestamp.from(now));
  }
}
