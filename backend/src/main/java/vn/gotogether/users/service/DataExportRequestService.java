package vn.gotogether.users.service;

import java.sql.Timestamp;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.users.api.DataExportApi;

@Service
@RequiredArgsConstructor
class DataExportRequestService implements DataExportApi {

  private final JdbcTemplate jdbc;
  private final SystemParameterApi params;
  private final Clock clock;

  /** ADM-24 BR-08: mỗi tài khoản một yêu cầu đang chờ, gửi lại không dời hạn. */
  @Override
  @Transactional
  public Instant request(long userId) {
    Instant now = Instant.now(clock);
    Instant dueAt = now.plus(Duration.ofDays(params.getInt(ParamKey.SYSTEM_DATA_EXPORT_DUE_DAYS)));
    jdbc.update(
        "INSERT INTO data_export_request (user_id, source, requested_at, due_at)"
            + " VALUES (?, 'WEB', ?, ?) ON CONFLICT (user_id) WHERE status = 'PENDING' DO NOTHING",
        userId,
        Timestamp.from(now),
        Timestamp.from(dueAt));
    return jdbc.queryForObject(
            "SELECT due_at FROM data_export_request WHERE user_id = ? AND status = 'PENDING'",
            Timestamp.class,
            userId)
        .toInstant();
  }
}
