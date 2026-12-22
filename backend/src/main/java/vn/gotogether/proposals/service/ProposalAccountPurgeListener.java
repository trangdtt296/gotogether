package vn.gotogether.proposals.service;

import lombok.RequiredArgsConstructor;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import vn.gotogether.users.api.AccountPurged;

/** Tài khoản xóa vĩnh viễn (APP-42 BR-03): đề xuất giữ lại nhưng không còn hiện tên người gửi. */
@Component
@RequiredArgsConstructor
class ProposalAccountPurgeListener {

  private final JdbcTemplate jdbc;

  @EventListener
  void onPurged(AccountPurged event) {
    jdbc.update("UPDATE mission_proposal SET show_name = FALSE WHERE user_id = ?", event.userId());
  }
}
