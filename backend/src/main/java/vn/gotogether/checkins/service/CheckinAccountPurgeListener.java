package vn.gotogether.checkins.service;

import lombok.RequiredArgsConstructor;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import vn.gotogether.users.api.AccountPurged;

/**
 * Tài khoản xóa vĩnh viễn (APP-42 BR-03): xóa lịch sử tọa độ check-in. Lượt làm vẫn giữ (thuộc
 * nhóm, gắn với nhiệm vụ nên vẫn biết thành phố để thống kê).
 */
@Component
@RequiredArgsConstructor
class CheckinAccountPurgeListener {

  private final JdbcTemplate jdbc;

  @EventListener
  void onPurged(AccountPurged event) {
    jdbc.update(
        "UPDATE mission_attempt SET latitude = NULL, longitude = NULL, accuracy_m = NULL"
            + " WHERE user_id = ?",
        event.userId());
  }
}
