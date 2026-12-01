package vn.gotogether.shared.mail;

import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/** Môi trường dev: không gửi email thật, ghi nội dung (kể cả mã OTP) ra log. */
@Slf4j
@Component
@ConditionalOnProperty(name = "app.mail.mode", havingValue = "log", matchIfMissing = true)
public class LogMailSender implements AppMailSender {

  @Override
  public void send(String to, String subject, String body) {
    log.info("[MAIL dev] to={} | subject={} | body={}", to, subject, body);
  }
}
