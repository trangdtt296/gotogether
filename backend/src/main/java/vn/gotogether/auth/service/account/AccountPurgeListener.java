package vn.gotogether.auth.service.account;

import lombok.RequiredArgsConstructor;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import vn.gotogether.users.api.AccountPurged;

/**
 * Tài khoản xóa vĩnh viễn (APP-42 BR-03, QĐ-30): xóa phiên đăng nhập, nhật ký đăng nhập (IP, thiết
 * bị), mã OTP và phiên xác thực email của người dùng. Chạy trong giao dịch xóa.
 */
@Component
@RequiredArgsConstructor
class AccountPurgeListener {

  private final JdbcTemplate jdbc;

  @EventListener
  void onPurged(AccountPurged event) {
    long userId = event.userId();
    jdbc.update("DELETE FROM user_session WHERE user_id = ?", userId);
    jdbc.update("DELETE FROM security_event_log WHERE user_id = ?", userId);
    jdbc.update("DELETE FROM verification_session WHERE user_id = ?", userId);
    if (event.emailNormalized() != null) {
      jdbc.update(
          "DELETE FROM verification_session WHERE email_normalized = ?", event.emailNormalized());
      jdbc.update("DELETE FROM email_otp WHERE email_normalized = ?", event.emailNormalized());
    }
  }
}
