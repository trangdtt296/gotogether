package vn.gotogether.auth.service.admin;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Email bảo mật của Web admin (ADM-01): cảnh báo khóa tạm (E2), link đặt lại mật khẩu (A1), thông
 * báo đổi mật khẩu (A3). Gửi <b>sau khi giao dịch commit</b>, trên luồng riêng: SMTP chậm / lỗi
 * không làm chậm hay rollback thao tác đăng nhập.
 *
 * <p>Nội dung email chưa có trong SRS: dùng bản tạm dưới đây (docs/ba-notes.md).
 */
@Slf4j
@Component
@RequiredArgsConstructor
class AdminMailer {

  private final AppMailSender mailSender;
  private final ApplicationEventPublisher publisher;

  record AdminMailRequested(String to, String subject, String body) {}

  /** E2: sai 5 lần liên tiếp, khóa đăng nhập {@code lockMinutes} phút. */
  void lockAlert(String to, int maxFailures, int lockMinutes) {
    publish(
        to,
        "GoTogether Admin: tạm khóa đăng nhập",
        """
        Xin chào,

        Tài khoản quản trị GoTogether của bạn vừa bị nhập sai %d lần liên tiếp, nên đăng nhập được \
        tạm khóa %d phút.

        Nếu không phải bạn, hãy đặt lại mật khẩu bằng "Quên mật khẩu?" ở trang đăng nhập và báo \
        Quản trị viên.

        GoTogether
        """
            .formatted(maxFailures, lockMinutes));
  }

  /** A1: link đặt lại mật khẩu, hạn {@code minutes} phút, dùng 1 lần. */
  void resetLink(String to, String link, long minutes) {
    publish(
        to,
        "GoTogether Admin: đặt lại mật khẩu",
        """
        Xin chào,

        Bấm vào link dưới đây để đặt lại mật khẩu quản trị GoTogether. Link hết hạn sau %d phút và \
        chỉ dùng được 1 lần.

        %s

        Nếu bạn không yêu cầu, hãy bỏ qua email này.

        GoTogether
        """
            .formatted(minutes, link));
  }

  /** ADM-23 AC-01: lời mời làm quản trị, link đặt mật khẩu hạn {@code hours} giờ, dùng 1 lần. */
  void invite(String to, String fullName, String roleLabel, String link, long hours) {
    publish(
        to,
        "GoTogether Admin: lời mời tham gia",
        """
        Xin chào %s,

        Bạn được mời làm %s trên GoTogether Admin. Bấm vào link dưới đây để đặt mật khẩu. Link hết \
        hạn sau %d giờ và chỉ dùng được 1 lần.

        %s

        Nếu bạn không biết lời mời này, hãy bỏ qua email.

        GoTogether
        """
            .formatted(fullName, roleLabel, hours, link));
  }

  /** A1, A3: mật khẩu vừa được đổi, các phiên khác đã đăng xuất. */
  void passwordChanged(String to) {
    publish(
        to,
        "GoTogether Admin: mật khẩu đã được đổi",
        """
        Xin chào,

        Mật khẩu quản trị GoTogether của bạn vừa được đổi. Các phiên đăng nhập khác đã được đăng \
        xuất.

        Nếu không phải bạn, hãy liên hệ Quản trị viên ngay.

        GoTogether
        """);
  }

  private void publish(String to, String subject, String body) {
    publisher.publishEvent(new AdminMailRequested(to, subject, body));
  }

  // fallbackExecution: gọi ngoài giao dịch thì gửi luôn
  @Async
  @TransactionalEventListener(fallbackExecution = true)
  public void send(AdminMailRequested mail) {
    try {
      mailSender.send(mail.to(), mail.subject(), mail.body());
    } catch (RuntimeException e) {
      // Không ghi địa chỉ email, link vào log
      log.warn("Không gửi được email bảo mật admin: {}", e.getClass().getSimpleName());
    }
  }
}
