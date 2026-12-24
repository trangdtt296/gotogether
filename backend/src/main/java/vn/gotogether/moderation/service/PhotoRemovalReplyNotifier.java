package vn.gotogether.moderation.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.shared.mail.AppMailSender;

/** Trả lời người gửi yêu cầu gỡ ảnh từ trang công khai qua email (ADM-24 A1, ADM-15 A4). */
@Slf4j
@Component
@RequiredArgsConstructor
class PhotoRemovalReplyNotifier {

  static final String SUBJECT = "Kết quả yêu cầu gỡ ảnh GoTogether";

  private final AppMailSender mailSender;

  record PhotoRemovalAnswered(long itemId, String email, String reply) {}

  @Async
  @TransactionalEventListener
  public void send(PhotoRemovalAnswered event) {
    try {
      mailSender.send(
          event.email(),
          SUBJECT,
          """
          Xin chào,

          GoTogether đã xem xét yêu cầu gỡ ảnh của bạn:

          %s

          Cần hỗ trợ thêm, bạn liên hệ hotro@gotogether.vn.

          GoTogether
          """
              .formatted(event.reply()));
    } catch (RuntimeException e) {
      // Không ghi địa chỉ email vào log
      log.warn(
          "Không gửi được email trả lời yêu cầu gỡ ảnh #{}: {}",
          event.itemId(),
          e.getClass().getSimpleName());
    }
  }
}
