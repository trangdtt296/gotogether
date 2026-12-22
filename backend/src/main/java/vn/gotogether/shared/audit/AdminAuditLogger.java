package vn.gotogether.shared.audit;

import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import java.util.regex.Pattern;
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

  private static final Pattern EMAIL =
      Pattern.compile("([A-Za-z0-9])[A-Za-z0-9._%+-]*@([A-Za-z0-9.-]+\\.[A-Za-z]{2,})");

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
    logChange(actorId, actorRole, ipAddress, action, targetType, targetId, null, null, reason);
  }

  /** Như {@link #log} kèm giá trị cũ → mới (ADM-25 luồng chính bước 1). */
  public void logChange(
      String actorId,
      String actorRole,
      String ipAddress,
      String action,
      String targetType,
      String targetId,
      String before,
      String after,
      String reason) {
    jdbc.update(
        """
        INSERT INTO admin_audit_log
            (occurred_at, actor_id, actor_role, ip_address, action, target_type, target_id,
             before_value, after_value, reason)
        VALUES (?, ?, ?, ?, ?, ?, ?, to_jsonb(CAST(? AS text)), to_jsonb(CAST(? AS text)), ?)
        """,
        Timestamp.from(Instant.now(clock)),
        truncate(actorId, ACTOR_MAX),
        actorRole,
        truncate(ipAddress, 45),
        action,
        targetType,
        targetId,
        maskEmails(before),
        maskEmails(after),
        truncate(maskEmails(reason), REASON_MAX));
  }

  /** ADM-25 BR-03: email trong giá trị cũ / mới, ghi chú chỉ lưu dạng che một phần. */
  static String maskEmails(String value) {
    return value == null ? null : EMAIL.matcher(value).replaceAll("$1***@$2");
  }

  private static String truncate(String value, int max) {
    return value == null || value.length() <= max ? value : value.substring(0, max);
  }
}
