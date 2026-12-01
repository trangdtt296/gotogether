package vn.gotogether.shared.mail;

/** Gửi email (OTP, cảnh báo). Dev: chỉ ghi log. Prod: SMTP. */
public interface AppMailSender {

  void send(String to, String subject, String body);
}
