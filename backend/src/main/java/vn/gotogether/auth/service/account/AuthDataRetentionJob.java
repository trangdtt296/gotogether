package vn.gotogether.auth.service.account;

import lombok.RequiredArgsConstructor;
import net.javacrumbs.shedlock.spring.annotation.SchedulerLock;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

/**
 * Thời hạn lưu (NFR-06, GT-033; KAN-21): nhật ký đăng nhập có IP / thiết bị và nhật ký gửi mã OTP
 * giữ {@code system.data_retention_days} ngày (ADM-22, mặc định 90) rồi xóa.
 */
@Component
@RequiredArgsConstructor
class AuthDataRetentionJob {

  private final JdbcTemplate jdbc;
  private final SystemParameterApi parameters;

  @Scheduled(cron = "0 15 3 * * *", zone = "Asia/Ho_Chi_Minh")
  @SchedulerLock(name = "auth-data-retention")
  @Transactional
  public void deleteExpired() {
    int days = parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS);
    jdbc.update(
        "DELETE FROM security_event_log WHERE occurred_at <= now() - make_interval(days => ?)",
        days);
    // Phiên xác thực trỏ tới mã OTP: xóa trước
    jdbc.update(
        """
        DELETE FROM verification_session WHERE otp_id IN
          (SELECT id FROM email_otp WHERE sent_at <= now() - make_interval(days => ?))
        """,
        days);
    jdbc.update("DELETE FROM email_otp WHERE sent_at <= now() - make_interval(days => ?)", days);
  }
}
