package vn.gotogether.auth.service.password;

import java.time.Clock;
import java.time.Instant;
import java.time.format.DateTimeFormatter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Email thông báo bảo mật khi mật khẩu vừa được đặt lại / tạo (BR-07 của APP-50). Gửi <b>sau khi
 * giao dịch commit</b>, trên luồng riêng: SMTP lỗi không làm hỏng việc đổi mật khẩu (chỉ ghi log).
 */
@Slf4j
@Component
@RequiredArgsConstructor
class PasswordChangedNotifier {

  static final String SUBJECT = "Mật khẩu GoTogether của bạn vừa được thay đổi";

  private static final DateTimeFormatter TIME =
      DateTimeFormatter.ofPattern("HH:mm 'ngày' dd/MM/yyyy");

  private final AppMailSender mailSender;

  /** Thời gian hiển thị theo múi giờ của {@code Clock} (app.time-zone, giờ Việt Nam). */
  private final Clock clock;

  /** Yêu cầu gửi email, chỉ được xử lý khi giao dịch đặt mật khẩu đã commit. */
  record PasswordChanged(String email, Instant changedAt, DeviceInfo device) {}

  @Async
  @TransactionalEventListener
  public void send(PasswordChanged event) {
    try {
      mailSender.send(
          event.email(),
          SUBJECT,
          body(TIME.withZone(clock.getZone()).format(event.changedAt()), event.device()));
    } catch (RuntimeException e) {
      // Không ghi địa chỉ email vào log
      log.warn("Không gửi được email thông báo đổi mật khẩu: {}", e.getClass().getSimpleName());
    }
  }

  static String body(String changedAt, DeviceInfo device) {
    return """
        Xin chào,

        Mật khẩu GoTogether của bạn vừa được thay đổi.

        Thời gian: %s
        Thiết bị: %s

        Nếu không phải bạn thực hiện, hãy liên hệ ngay hotro@gotogether.vn để được hỗ trợ.

        GoTogether
        """
        .formatted(changedAt, deviceLabel(device));
  }

  /** Loại thiết bị (BR-07): tên máy nếu app gửi lên, kèm hệ điều hành. */
  static String deviceLabel(DeviceInfo device) {
    if (device == null) {
      return "Không rõ";
    }
    String platform = device.platform() == null ? null : device.platform().name();
    String name = device.deviceName();
    if (name != null && !name.isBlank()) {
      return platform == null ? name : name + " (" + platform + ")";
    }
    return platform == null ? "Không rõ" : platform;
  }
}
