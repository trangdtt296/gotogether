package vn.gotogether.support;

import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;

/**
 * Dọn dữ liệu của test tích hợp <b>không</b> chạy trong {@code @Transactional} (cần commit thật:
 * listener sau commit, nhiều luồng đồng thời, lần gửi lỗi được rollback). Database dùng chung với
 * dev nên mỗi test dùng email / tên / IP riêng có tiền tố của nó và gọi {@link #deleteByPrefix} ở
 * {@code @AfterEach}.
 */
public final class CommittedTestData {

  private final JdbcTemplate jdbc;

  public CommittedTestData(JdbcTemplate jdbc) {
    this.jdbc = jdbc;
  }

  /**
   * Xóa tài khoản có tên đăng nhập hoặc email bắt đầu bằng {@code prefix}, cùng mã OTP, phiên xác
   * thực, phiên đăng nhập, đồng ý điều khoản và nhật ký bảo mật liên quan.
   */
  public void deleteByPrefix(String prefix) {
    String like = prefix + "%";
    List<Long> users =
        jdbc.queryForList(
            "SELECT id FROM app_user WHERE username LIKE ? OR email_normalized LIKE ?",
            Long.class,
            like,
            like);
    for (Long id : users) {
      for (String table :
          List.of(
              "user_session",
              "user_consent",
              "user_identity",
              "security_event_log",
              "verification_session",
              "account_deletion_request")) {
        jdbc.update("DELETE FROM " + table + " WHERE user_id = ?", id);
      }
    }
    jdbc.update("DELETE FROM verification_session WHERE email_normalized LIKE ?", like);
    jdbc.update("DELETE FROM email_otp WHERE email_normalized LIKE ?", like);
    for (Long id : users) {
      jdbc.update("DELETE FROM app_user WHERE id = ?", id);
    }
  }

  /** Xóa nhật ký bảo mật ghi theo IP của test (định danh không tồn tại không có user_id). */
  public void deleteSecurityEventsByIp(String ip) {
    jdbc.update("DELETE FROM security_event_log WHERE ip_address = ?", ip);
  }
}
