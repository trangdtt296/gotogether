package vn.gotogether.moderation.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Yêu cầu gỡ ảnh gửi từ trang công khai (ADM-24 A1): không có danh mục và tài khoản người gửi. */
@Repository
@RequiredArgsConstructor
public class PhotoRemovalRequestRepository {

  private static final String DUE_CONTACTS =
      " WHERE queue = 'PHOTO_REMOVAL' AND category IS NULL AND status IN ('RESPONDED', 'CLOSED')"
          + " AND (reporter_email IS NOT NULL OR reporter_ip IS NOT NULL)"
          + " AND created_at <= now() - make_interval(days => ?)";

  private final JdbcTemplate jdbc;

  /** Xếp hàng các lần gửi để đếm giới hạn và chống trùng đúng khi gửi song song. */
  public void lockSubmissions() {
    jdbc.queryForList("SELECT pg_advisory_xact_lock(hashtext('photo_removal_request'))::text");
  }

  public boolean exists(UUID clientRequestId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM moderation_item"
                + " WHERE client_request_id = ? AND reporter_user_id IS NULL)",
            Boolean.class,
            clientRequestId));
  }

  public int countByEmail(String email, Instant since) {
    return count("reporter_email", email, since);
  }

  public int countByIp(String ipAddress, Instant since) {
    return count("reporter_ip", ipAddress, since);
  }

  private int count(String column, String value, Instant since) {
    Integer n =
        jdbc.queryForObject(
            "SELECT count(*) FROM moderation_item WHERE " + column + " = ? AND created_at > ?",
            Integer.class,
            value,
            Timestamp.from(since));
    return n == null ? 0 : n;
  }

  public long insert(
      UUID clientRequestId,
      String email,
      String ipAddress,
      String description,
      Instant submittedAt,
      Instant dueAt) {
    Long id =
        jdbc.queryForObject(
            """
            INSERT INTO moderation_item
                (queue, client_request_id, reporter_email, reporter_ip, description, due_at,
                 created_at)
            VALUES ('PHOTO_REMOVAL', ?, ?, ?, ?, ?, ?) RETURNING id
            """,
            Long.class,
            clientRequestId,
            email,
            ipAddress,
            description,
            Timestamp.from(dueAt),
            Timestamp.from(submittedAt));
    return id == null ? 0 : id;
  }

  public long countDueContacts(int days) {
    Long n =
        jdbc.queryForObject(
            "SELECT count(*) FROM moderation_item" + DUE_CONTACTS, Long.class, days);
    return n == null ? 0 : n;
  }

  public int clearDueContacts(int days) {
    return jdbc.update(
        "UPDATE moderation_item SET reporter_email = NULL, reporter_ip = NULL" + DUE_CONTACTS,
        days);
  }
}
