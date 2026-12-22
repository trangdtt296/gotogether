package vn.gotogether.auth.service.otp;

/**
 * Dịch vụ email không nhận yêu cầu gửi mã (V-10 của APP-49). Lần lỗi này không tính vào giới hạn
 * gửi mã: giao dịch phải rollback dòng {@code email_otp} vừa thêm.
 */
public class OtpDeliveryException extends RuntimeException {

  public OtpDeliveryException(Throwable cause) {
    super("Không gửi được email mã xác nhận", cause);
  }
}
