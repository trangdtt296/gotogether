package vn.gotogether.auth.service.account;

import java.time.Clock;
import java.time.Instant;
import java.time.format.DateTimeFormatter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Email xác nhận yêu cầu xóa tài khoản kèm ngày xóa vĩnh viễn (A3 bước 3 của APP-42). Gửi sau khi
 * giao dịch commit; gửi lỗi thì yêu cầu xóa vẫn giữ.
 */
@Slf4j
@Component
@RequiredArgsConstructor
class AccountDeletionNotifier {

  static final String SUBJECT = "Yêu cầu xóa tài khoản GoTogether";

  private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");

  private final AppMailSender mailSender;

  /** Ngày hiển thị theo múi giờ của {@code Clock} (giờ Việt Nam). */
  private final Clock clock;

  record DeletionRequested(String email, Instant purgeAfter) {}

  @Async
  @TransactionalEventListener
  public void send(DeletionRequested event) {
    try {
      mailSender.send(
          event.email(), SUBJECT, body(DATE.withZone(clock.getZone()).format(event.purgeAfter())));
    } catch (RuntimeException e) {
      // Không ghi địa chỉ email vào log
      log.warn("Không gửi được email xác nhận xóa tài khoản: {}", e.getClass().getSimpleName());
    }
  }

  static String body(String purgeDate) {
    return """
        Xin chào,

        Chúng tôi đã nhận yêu cầu xóa tài khoản GoTogether của bạn.

        Thông tin cá nhân của bạn sẽ bị xóa vĩnh viễn vào ngày %s. Trước ngày này, bạn chỉ cần \
        đăng nhập lại và chọn "Khôi phục tài khoản" để hủy yêu cầu xóa.

        Nếu không phải bạn thực hiện, hãy đăng nhập lại ngay để khôi phục và liên hệ \
        hotro@gotogether.vn.

        GoTogether
        """
        .formatted(purgeDate);
  }
}
