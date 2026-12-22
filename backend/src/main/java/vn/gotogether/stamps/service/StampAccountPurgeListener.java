package vn.gotogether.stamps.service;

import lombok.RequiredArgsConstructor;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import vn.gotogether.users.api.AccountPurged;

/**
 * Tài khoản xóa vĩnh viễn (APP-42 BR-03): xóa cài đặt poster cá nhân. Tem, huy hiệu giữ nguyên (kỷ
 * niệm chung của nhóm, QĐ-30).
 */
@Component
@RequiredArgsConstructor
class StampAccountPurgeListener {

  private final JdbcTemplate jdbc;

  @EventListener
  void onPurged(AccountPurged event) {
    jdbc.update("DELETE FROM user_poster_setting WHERE user_id = ?", event.userId());
  }
}
