package vn.gotogether.auth.service.otp;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import vn.gotogether.auth.repository.EmailOtpRepository;
import vn.gotogether.shared.mail.AppMailSender;

/** Gửi email mã xác nhận sau khi giao dịch commit (ADM-24 E1). */
@Slf4j
@Component
@RequiredArgsConstructor
class OtpMailListener {

  private final AppMailSender mailSender;
  private final EmailOtpRepository otps;

  record OtpMail(long otpId, String to, String subject, String body) {

    /** Không để mã hay địa chỉ email lọt vào log. */
    @Override
    public String toString() {
      return "OtpMail[otpId=" + otpId + "]";
    }
  }

  @Async
  @TransactionalEventListener
  public void send(OtpMail mail) {
    try {
      mailSender.send(mail.to(), mail.subject(), mail.body());
    } catch (RuntimeException e) {
      log.warn("Không gửi được email mã xác nhận: {}", e.getClass().getSimpleName());
      // BR-03 của APP-04: lần gửi lỗi do hệ thống không tính vào giới hạn
      otps.deleteById(mail.otpId());
    }
  }
}
