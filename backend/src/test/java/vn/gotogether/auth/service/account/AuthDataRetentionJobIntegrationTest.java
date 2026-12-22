package vn.gotogether.auth.service.account;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

/** KAN-21, NFR-06: nhật ký đăng nhập và mã OTP chỉ giữ {@code system.data_retention_days} ngày. */
@SpringBootTest
@Transactional
class AuthDataRetentionJobIntegrationTest {

  @Autowired AuthDataRetentionJob job;
  @Autowired JdbcTemplate jdbc;
  @Autowired SystemParameterApi parameters;

  @Test
  void NFR06_deletesLoginLogAndOtpOlderThanRetention() {
    int days = parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS);
    long oldLog = log("now() - interval '" + (days + 1) + " days'");
    long newLog = log("now() - interval '" + (days - 1) + " days'");
    long oldOtp = otp("now() - interval '" + (days + 1) + " days'");
    long newOtp = otp("now() - interval '1 day'");
    jdbc.update(
        "INSERT INTO verification_session (email, email_normalized, purpose, token_hash, otp_id,"
            + " expires_at) VALUES ('zt@example.com', 'zt@example.com', 'REGISTER', 'zt-vs', ?,"
            + " now())",
        oldOtp);

    job.deleteExpired();

    assertThat(exists("security_event_log", oldLog)).isFalse();
    assertThat(exists("security_event_log", newLog)).isTrue();
    assertThat(exists("email_otp", oldOtp)).isFalse();
    assertThat(exists("email_otp", newOtp)).isTrue();
  }

  private long log(String at) {
    return jdbc.queryForObject(
        "INSERT INTO security_event_log (event_type, ip_address, occurred_at)"
            + " VALUES ('LOGIN_SUCCESS', '10.0.0.1', "
            + at
            + ") RETURNING id",
        Long.class);
  }

  private long otp(String at) {
    return jdbc.queryForObject(
        "INSERT INTO email_otp (email_normalized, purpose, code_hash, expires_at, sent_at)"
            + " VALUES ('zt@example.com', 'REGISTER', 'x', now(), "
            + at
            + ") RETURNING id",
        Long.class);
  }

  private boolean exists(String table, long id) {
    return jdbc.queryForObject("SELECT COUNT(*) FROM " + table + " WHERE id = ?", Integer.class, id)
        > 0;
  }
}
