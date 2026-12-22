package vn.gotogether.auth.service.account;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.maintenance.DueDataCleaner;
import vn.gotogether.shared.maintenance.DueDataKind;

/**
 * ADM-22 BR-06 (2), (3), NFR-06, QĐ-82: nhật ký đăng nhập có IP / thiết bị và nhật ký gửi mã OTP
 * quá {@code system.data_retention_days} ngày; phiên xác thực email đã hết hạn (APP-49 BR-10).
 */
@Component
@RequiredArgsConstructor
class AuthDataCleaner implements DueDataCleaner {

  private static final String OLD_LOGS =
      "FROM security_event_log WHERE occurred_at <= now() - make_interval(days => ?)";
  private static final String OLD_OTPS =
      "FROM email_otp WHERE sent_at <= now() - make_interval(days => ?)";
  // Phiên hết hạn, hoặc trỏ tới mã OTP sắp xóa (khóa ngoại)
  private static final String DUE_SESSIONS =
      "FROM verification_session WHERE expires_at <= now()"
          + " OR otp_id IN (SELECT id "
          + OLD_OTPS
          + ")";

  private final JdbcTemplate jdbc;
  private final SystemParameterApi parameters;

  @Override
  public DueDataKind kind() {
    return DueDataKind.LOGS;
  }

  @Override
  @Transactional(readOnly = true)
  public long countDue() {
    int days = days();
    return count(OLD_LOGS, days) + count(OLD_OTPS, days) + count(DUE_SESSIONS, days);
  }

  @Override
  @Transactional
  public long cleanDue() {
    int days = days();
    return jdbc.update("DELETE " + DUE_SESSIONS, days)
        + jdbc.update("DELETE " + OLD_LOGS, days)
        + jdbc.update("DELETE " + OLD_OTPS, days);
  }

  private int days() {
    return parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS);
  }

  private long count(String from, int days) {
    Long n = jdbc.queryForObject("SELECT count(*) " + from, Long.class, days);
    return n == null ? 0 : n;
  }
}
