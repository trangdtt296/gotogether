package vn.gotogether.auth.service.login;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.repository.SecurityEventRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Email cảnh báo khi tài khoản bị khóa tạm do sai mật khẩu (BR-05 của APP-03): tối đa {@code
 * auth.lock_email.per_hour} email mỗi giờ cho mỗi tài khoản.
 *
 * <p>Hai bước:
 *
 * <ol>
 *   <li>{@link #notifyLocked}: chạy trong giao dịch đăng nhập, kiểm tra giới hạn mỗi giờ, ghi nhật
 *       ký {@code LOCK_ALERT_EMAIL_SENT} và phát {@link LockAlertRequested}.
 *   <li>{@link #send}: gửi email <b>sau khi giao dịch commit</b>, trên luồng riêng. SMTP chậm hay
 *       lỗi không giữ khóa dòng {@code app_user} và không làm rollback bộ đếm sai mật khẩu / thời
 *       điểm khóa (lỗi chỉ ghi log).
 * </ol>
 *
 * <p>Nội dung email chưa có trong SRS (câu hỏi mở 3 của APP-03): dùng bản tạm dưới đây.
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class LockAlertNotifier {

  static final String SUBJECT = "GoTogether: tạm khóa đăng nhập bằng mật khẩu";

  private final SecurityEventRepository events;
  private final SystemParameterApi params;
  private final AppMailSender mailSender;
  private final SecurityEventLogger logger;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /** Yêu cầu gửi email cảnh báo, chỉ được xử lý khi giao dịch đăng nhập đã commit. */
  record LockAlertRequested(String email, int maxFailures, int lockMinutes) {}

  public void notifyLocked(
      long userId, String email, int maxFailures, int lockMinutes, LoginContext ctx) {
    if (email == null || email.isBlank()) {
      return;
    }
    Instant since = Instant.now(clock).minus(Duration.ofHours(1));
    long sentLastHour =
        events.countByUserIdAndEventTypeAndOccurredAtAfter(
            userId, SecurityEventType.LOCK_ALERT_EMAIL_SENT, since);
    if (sentLastHour >= params.getInt(ParamKey.AUTH_LOCK_EMAIL_PER_HOUR)) {
      return;
    }
    // Ghi trước khi gửi: giới hạn mỗi giờ tính theo lần yêu cầu gửi, kể cả khi SMTP lỗi
    logger.log(SecurityEventType.LOCK_ALERT_EMAIL_SENT, userId, null, ctx, null);
    publisher.publishEvent(new LockAlertRequested(email, maxFailures, lockMinutes));
  }

  @Async
  @TransactionalEventListener
  public void send(LockAlertRequested event) {
    try {
      mailSender.send(event.email(), SUBJECT, body(event.maxFailures(), event.lockMinutes()));
    } catch (RuntimeException e) {
      // Không ghi địa chỉ email vào log
      log.warn("Không gửi được email cảnh báo khóa tạm: {}", e.getClass().getSimpleName());
    }
  }

  static String body(int maxFailures, int lockMinutes) {
    return """
        Xin chào,

        Tài khoản GoTogether của bạn vừa bị nhập sai mật khẩu %d lần liên tiếp, nên đăng nhập bằng \
        mật khẩu được tạm khóa %d phút.

        Nếu đó là bạn, hãy chờ hết thời gian khóa hoặc đặt lại mật khẩu bằng "Quên mật khẩu?" trong \
        app. Bạn vẫn đăng nhập được bằng Google / Apple nếu đã liên kết.

        Nếu không phải bạn, hãy đặt lại mật khẩu ngay để bảo vệ tài khoản.

        GoTogether
        """
        .formatted(maxFailures, lockMinutes);
  }
}
