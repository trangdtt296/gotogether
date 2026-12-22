package vn.gotogether.checkins.service;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.maintenance.DueDataCleaner;
import vn.gotogether.shared.maintenance.DueDataKind;

/**
 * ADM-22 BR-06 (2), NFR-06, QĐ-82: tọa độ check-in quá {@code system.data_retention_days} ngày thì
 * xóa, lượt làm giữ lại (mức thành phố qua nhiệm vụ để thống kê).
 */
@Component
@RequiredArgsConstructor
class CheckinLocationCleaner implements DueDataCleaner {

  private static final String DUE =
      " FROM mission_attempt WHERE latitude IS NOT NULL"
          + " AND checkin_at <= now() - make_interval(days => ?)";

  private final JdbcTemplate jdbc;
  private final SystemParameterApi parameters;

  @Override
  public DueDataKind kind() {
    return DueDataKind.CHECKIN_LOCATIONS;
  }

  @Override
  @Transactional(readOnly = true)
  public long countDue() {
    Long n = jdbc.queryForObject("SELECT count(*)" + DUE, Long.class, days());
    return n == null ? 0 : n;
  }

  @Override
  @Transactional
  public long cleanDue() {
    return jdbc.update(
        "UPDATE mission_attempt SET latitude = NULL, longitude = NULL, accuracy_m = NULL"
            + " WHERE id IN (SELECT id"
            + DUE
            + ")",
        days());
  }

  private int days() {
    return parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS);
  }
}
