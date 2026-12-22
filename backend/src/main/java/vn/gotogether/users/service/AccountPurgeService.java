package vn.gotogether.users.service;

import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import java.util.HexFormat;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import vn.gotogether.groups.api.GroupAccountApi;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.users.api.AccountPurged;

/**
 * Xóa vĩnh viễn và ẩn danh hóa tài khoản hết 30 ngày chờ xóa (APP-42 BR-03, BR-11; QĐ-30; NFR-06;
 * database-v1 mục 5; KAN-21).
 *
 * <ul>
 *   <li>PII trên {@code app_user} xóa trắng (giữ dòng để tem, ảnh kép, lượt hoàn thành của nhóm còn
 *       trỏ tới), {@code status = DELETED}, gán mã ẩn danh {@code Deleted_User_#xxxx}. Tên hiển thị
 *       thay bằng "Người dùng đã rời đi" để mọi chỗ hiện tên người khác hiện đúng chữ này.
 *   <li>Xóa liên kết Google / Apple, thiết bị, cài đặt thông báo, ảnh đại diện đã tải lên.
 *   <li>Bản ghi đồng ý điều khoản gỡ {@code user_id}, giữ mã ẩn danh để chứng minh sự đồng ý.
 *   <li>Rời mọi nhóm ({@link GroupAccountApi}); module khác dọn phần của mình qua {@link
 *       AccountPurged}.
 * </ul>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AccountPurgeService {

  /** APP-42 BR-03: tên hiện ở Album / Hộ chiếu của thành viên còn lại. */
  static final String DELETED_NAME = "Người dùng đã rời đi";

  private static final int BATCH = 200;

  private final JdbcTemplate jdbc;
  private final GroupAccountApi groups;
  private final NotificationApi notifications;
  private final FileStorage storage;
  private final ApplicationEventPublisher events;
  private final Clock clock;

  /** Số yêu cầu xóa đã tới hạn mà tài khoản chưa khôi phục (ADM-02 BR-06, ADM-22 BR-06). */
  public long countDue() {
    Long n =
        jdbc.queryForObject(
            """
            SELECT count(*)
            FROM account_deletion_request r
            JOIN app_user u ON u.id = r.user_id
            WHERE r.status = 'PENDING' AND r.purge_after <= ? AND u.status = 'PENDING_DELETION'
            """,
            Long.class,
            Timestamp.from(Instant.now(clock)));
    return n == null ? 0 : n;
  }

  /**
   * APP-49 BR-12, APP-03 BR-15 (QĐ-82): tài khoản đã hết 30 ngày chờ xóa thì xóa ngay khi có người
   * đăng nhập hoặc đăng ký bằng nó, không chờ admin dọn.
   *
   * @return {@code true} nếu tài khoản đã hết hạn và vừa bị xóa
   */
  @Transactional
  public boolean purgeIfExpired(long userId) {
    List<Long> due =
        jdbc.queryForList(
            "SELECT id FROM account_deletion_request"
                + " WHERE user_id = ? AND status = 'PENDING' AND purge_after <= ?",
            Long.class,
            userId,
            Timestamp.from(Instant.now(clock)));
    return !due.isEmpty() && purge(due.getFirst());
  }

  /** Yêu cầu xóa đã tới hạn mà tài khoản chưa khôi phục. */
  public List<Long> dueRequests() {
    return jdbc.queryForList(
        """
        SELECT r.id
        FROM account_deletion_request r
        JOIN app_user u ON u.id = r.user_id
        WHERE r.status = 'PENDING' AND r.purge_after <= ? AND u.status = 'PENDING_DELETION'
        ORDER BY r.purge_after, r.id
        LIMIT ?
        """,
        Long.class,
        Timestamp.from(Instant.now(clock)),
        BATCH);
  }

  /**
   * Xóa vĩnh viễn theo một yêu cầu. Khóa dòng trước: người dùng vừa khôi phục (APP-03 A8) hoặc yêu
   * cầu đã xử lý thì bỏ qua.
   *
   * @return {@code true} nếu đã xóa
   */
  @Transactional
  public boolean purge(long requestId) {
    Instant now = Instant.now(clock);
    List<Target> targets =
        jdbc.query(
            """
            SELECT u.id, u.email_normalized, u.avatar_url
            FROM account_deletion_request r
            JOIN app_user u ON u.id = r.user_id
            WHERE r.id = ? AND r.status = 'PENDING' AND r.purge_after <= ?
              AND u.status = 'PENDING_DELETION'
            FOR UPDATE OF r, u
            """,
            (rs, i) ->
                new Target(rs.getLong("id"), rs.getString("email_normalized"), rs.getString(3)),
            requestId,
            Timestamp.from(now));
    if (targets.isEmpty()) {
      return false;
    }
    Target t = targets.getFirst();
    long userId = t.userId();

    // (3) Kỷ niệm nhóm giữ nguyên; người dùng rời mọi nhóm
    groups.removeDeletedAccount(userId);
    notifications.deleteAll(userId);
    // Phiên đăng nhập, nhật ký đăng nhập, mã OTP, tọa độ check-in, thông báo… ở module khác
    events.publishEvent(new AccountPurged(userId, t.email()));

    String anonRef =
        "Deleted_User_#" + HexFormat.of().toHexDigits(ThreadLocalRandom.current().nextLong());
    jdbc.update("DELETE FROM user_identity WHERE user_id = ?", userId);
    jdbc.update("DELETE FROM user_device WHERE user_id = ?", userId);
    jdbc.update("DELETE FROM user_notification_setting WHERE user_id = ?", userId);
    jdbc.update("DELETE FROM data_export_request WHERE user_id = ?", userId);
    // Giữ bản ghi đồng ý ở dạng ẩn danh (NFR-06: 5 năm sau khi xóa)
    jdbc.update(
        "UPDATE user_consent SET user_id = NULL, anon_ref = ?, ip_address = NULL WHERE user_id = ?",
        anonRef,
        userId);
    jdbc.update(
        """
        UPDATE app_user SET
          username = NULL, email = NULL, email_normalized = NULL, password_hash = NULL,
          display_name = ?, birth_date_enc = NULL, birth_year = NULL, gender = NULL,
          avatar_url = NULL, avatar_hidden = FALSE, lock_reason = NULL,
          failed_password_count = 0, password_locked_until = NULL, last_active_at = NULL,
          status = 'DELETED', deleted_at = ?, anon_ref = ?, updated_at = ?, updated_by = 'SYSTEM'
        WHERE id = ?
        """,
        DELETED_NAME,
        Timestamp.from(now),
        anonRef,
        Timestamp.from(now),
        userId);
    jdbc.update(
        """
        UPDATE account_deletion_request
        SET status = 'COMPLETED', completed_at = ?, email_normalized = NULL
        WHERE user_id = ? AND status = 'PENDING'
        """,
        Timestamp.from(now),
        userId);
    deleteAvatarAfterCommit(t.avatar());
    log.info("Đã xóa vĩnh viễn tài khoản theo yêu cầu xóa {}", requestId);
    return true;
  }

  /** Ảnh đã tải lên là khóa file; ảnh Google là địa chỉ ngoài, không xóa được. */
  private void deleteAvatarAfterCommit(String avatar) {
    if (avatar == null || avatar.isBlank() || avatar.startsWith("http")) {
      return;
    }
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
          @Override
          public void afterCommit() {
            try {
              storage.delete(avatar);
            } catch (RuntimeException e) {
              log.warn("Không xóa được ảnh đại diện của tài khoản đã xóa", e);
            }
          }
        });
  }

  private record Target(long userId, String email, String avatar) {}
}
