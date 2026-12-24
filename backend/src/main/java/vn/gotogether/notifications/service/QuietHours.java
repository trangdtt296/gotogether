package vn.gotogether.notifications.service;

import java.time.Clock;
import java.time.LocalTime;
import java.time.ZoneId;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * ADM-21 BR-02, V-02: không gửi thông báo thủ công từ 22:00 tới 07:00, giờ Việt Nam. Giờ cố định vì
 * câu chữ MSG-A21-03 ghi sẵn.
 */
@Component
@RequiredArgsConstructor
class QuietHours {

  private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
  private static final LocalTime FROM = LocalTime.of(22, 0);
  private static final LocalTime TO = LocalTime.of(7, 0);

  private final Clock clock;

  boolean active() {
    LocalTime now = LocalTime.now(clock.withZone(ZONE));
    return !now.isBefore(FROM) || now.isBefore(TO);
  }
}
