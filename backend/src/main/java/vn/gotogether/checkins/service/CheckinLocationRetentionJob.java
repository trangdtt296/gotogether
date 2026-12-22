package vn.gotogether.checkins.service;

import lombok.RequiredArgsConstructor;
import net.javacrumbs.shedlock.spring.annotation.SchedulerLock;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

/**
 * Thời hạn lưu tọa độ check-in (NFR-06, GT-033; KAN-21): quá {@code system.data_retention_days}
 * ngày (ADM-22, mặc định 90) thì xóa tọa độ, chỉ còn mức thành phố (qua nhiệm vụ) để thống kê.
 */
@Component
@RequiredArgsConstructor
class CheckinLocationRetentionJob {

  private final JdbcTemplate jdbc;
  private final SystemParameterApi parameters;

  @Scheduled(cron = "0 20 3 * * *", zone = "Asia/Ho_Chi_Minh")
  @SchedulerLock(name = "checkin-location-retention")
  public void clearExpired() {
    jdbc.update(
        """
        UPDATE mission_attempt SET latitude = NULL, longitude = NULL, accuracy_m = NULL
        WHERE latitude IS NOT NULL AND checkin_at <= now() - make_interval(days => ?)
        """,
        parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS));
  }
}
