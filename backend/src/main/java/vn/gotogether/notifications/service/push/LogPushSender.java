package vn.gotogether.notifications.service.push;

import java.util.List;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/**
 * Môi trường dev / test: không gửi push thật, ghi tiêu đề và số máy nhận ra log (không ghi token).
 */
@Slf4j
@Component
@ConditionalOnProperty(name = "app.push.mode", havingValue = "log", matchIfMissing = true)
public class LogPushSender implements PushSender {

  @Override
  public PushResult send(PushMessage message) {
    log.info(
        "[PUSH dev] {} máy | title={} | body={} | data={}",
        message.tokens().size(),
        message.title(),
        message.body(),
        message.data());
    return new PushResult(message.tokens().size(), List.of());
  }
}
