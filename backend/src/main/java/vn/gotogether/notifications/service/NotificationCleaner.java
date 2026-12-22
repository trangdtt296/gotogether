package vn.gotogether.notifications.service;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.shared.maintenance.DueDataCleaner;
import vn.gotogether.shared.maintenance.DueDataKind;

/**
 * APP-39 BR-02, ADM-22 BR-06 (4), QĐ-82: danh sách chỉ hiện thông báo trong 90 ngày; dữ liệu cũ hơn
 * xóa khi admin bấm “Dọn dữ liệu”.
 */
@Component
@RequiredArgsConstructor
class NotificationCleaner implements DueDataCleaner {

  /** APP-39 BR-02: số ngày cố định, không phải tham số ADM-22. */
  static final int KEEP_DAYS = 90;

  private static final String DUE =
      " FROM notification WHERE created_at <= now() - make_interval(days => ?)";

  private final JdbcTemplate jdbc;

  @Override
  public DueDataKind kind() {
    return DueDataKind.NOTIFICATIONS;
  }

  @Override
  @Transactional(readOnly = true)
  public long countDue() {
    Long n = jdbc.queryForObject("SELECT count(*)" + DUE, Long.class, KEEP_DAYS);
    return n == null ? 0 : n;
  }

  @Override
  @Transactional
  public long cleanDue() {
    return jdbc.update("DELETE" + DUE, KEEP_DAYS);
  }
}
