package vn.gotogether.auth.service.otp;

import lombok.Getter;

/**
 * Email đã vượt giới hạn gửi mã (BR-03 của APP-04). Mỗi màn hình đổi sang MSG của mình (MSG-49-09,
 * MSG-04-05…).
 */
@Getter
public class OtpSendLimitException extends RuntimeException {

  /** Số phút phải chờ, làm tròn lên. */
  private final long waitMinutes;

  public OtpSendLimitException(long waitMinutes) {
    super("Vượt giới hạn gửi mã");
    this.waitMinutes = waitMinutes;
  }
}
