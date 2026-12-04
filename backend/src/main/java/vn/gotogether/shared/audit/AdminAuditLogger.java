package vn.gotogether.shared.audit;

import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Ghi {@code admin_audit_log} (ADM-25, NFR-08): bảng chỉ ghi thêm. Không ghi mật khẩu, mã 2 bước,
 * token, mã voucher vào bất kỳ cột nào.
 */
@Component
@RequiredArgsConstructor
public class AdminAuditLogger {

  private static final int ACTOR_MAX = 100;
  private static final int REASON_MAX = 500;

  private final JdbcTemplate jdbc;
  private final Clock clock;

  /**
   * @param actorId id tài khoản admin; chưa xác định được tài khoản (đăng nhập sai email) thì ghi
   *     email đã che một phần
   * @param action mã thao tác, vd {@code ADMIN_LOGIN_SUCCESS}
   * @param reason ghi chú ngắn (kết quả, lý do), không chứa dữ liệu bí mật
   */
  public void log(
      String actorId,
      String actorRole,
      String ipAddress,
      String action,
      String targetType,
      String targetId,
      String reason) {
    jdbc.update(
        """
        INSERT INTO admin_audit_log
            (occurred_at, actor_id, actor_role, ip_address, action, target_type, target_id, reason)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        Timestamp.from(Instant.now(clock)),
        truncate(actorId, ACTOR_MAX),
        actorRole,
        truncate(ipAddress, 45),
        action,
        targetType,
        targetId,
        truncate(reason, REASON_MAX));
  }

  private static String truncate(String value, int max) {
    return value == null || value.length() <= max ? value : value.substring(0, max);
  }
}
