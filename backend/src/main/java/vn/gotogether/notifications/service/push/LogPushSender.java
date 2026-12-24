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
  public List<PushResult> sendAll(List<PushMessage> messages) {
    if (!messages.isEmpty()) {
      PushMessage first = messages.getFirst();
      log.info(
          "[PUSH dev] {} người, {} máy | title={} | body={} | data={}",
          messages.size(),
          messages.stream().mapToInt(m -> m.tokens().size()).sum(),
          first.title(),
          first.body(),
          first.data());
    }
    return messages.stream().map(m -> new PushResult(m.tokens().size(), List.of())).toList();
  }
}
