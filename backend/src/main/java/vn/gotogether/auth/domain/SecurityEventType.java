package vn.gotogether.auth.domain;

import java.util.List;

/** Loại sự kiện trong {@code security_event_log} (APP-03). */
public enum SecurityEventType {
  LOGIN_SUCCESS,
  /** Sai tên đăng nhập / email hoặc mật khẩu (tính vào ngưỡng theo IP / thiết bị). */
  LOGIN_FAILED,
  /** Đăng nhập bằng mật khẩu trong lúc tài khoản đang khóa tạm (MSG-03-04). */
  LOGIN_PASSWORD_LOCKED,
  /** Tài khoản vừa bị khóa tạm do sai mật khẩu quá số lần (BR-05). */
  PASSWORD_LOCK_STARTED,
  /** Bị chặn vì IP / thiết bị thất bại quá ngưỡng (BR-13, MSG-03-10). */
  LOGIN_THROTTLED,
  /** Mã xác thực ứng dụng không hợp lệ (BR-13, MSG-03-11). */
  LOGIN_ATTESTATION_REJECTED,
  /** Đúng thông tin nhưng tài khoản bị khóa do vi phạm (MSG-01-05). */
  LOGIN_ACCOUNT_LOCKED,
  /** Đúng thông tin, tài khoản đang chờ xóa (A8, MSG-03-12). */
  LOGIN_PENDING_DELETION,
  ACCOUNT_RESTORED,
  /** Email cảnh báo khóa tạm đã gửi (BR-05: giới hạn số email mỗi giờ). */
  LOCK_ALERT_EMAIL_SENT,
  SOCIAL_LOGIN_SUCCESS,
  /** Google / Apple không xác thực được (MSG-03-07). */
  SOCIAL_LOGIN_FAILED,
  /** Tự liên kết Google / Apple vào tài khoản trùng email (BR-06). */
  SOCIAL_IDENTITY_LINKED,
  /** Tạo tài khoản mới qua Google / Apple (A1, A9). */
  SOCIAL_SIGNUP,
  /** Gửi mã đặt lại mật khẩu (APP-48). */
  PASSWORD_RESET_REQUESTED,
  /** Đặt mật khẩu mới thành công (APP-50); kèm thiết bị để tra soát. */
  PASSWORD_RESET,
  /** Đặt mật khẩu lần đầu cho tài khoản Google / Apple qua "Quên mật khẩu?" (APP-48, APP-50). */
  PASSWORD_CREATED,
  /** Đổi mật khẩu thành công ở APP-51. */
  PASSWORD_CHANGED,
  /** Nhập sai mật khẩu hiện tại ở APP-51 (tính vào bộ đếm chung với APP-03, BR-04). */
  PASSWORD_CHANGE_FAILED,
  /** Liên kết Google ở APP-42 (A1). */
  SOCIAL_IDENTITY_LINK_ADDED,
  /** Hủy liên kết Google ở APP-42 (A4). */
  SOCIAL_IDENTITY_UNLINKED,
  /** Gửi mã xác thực lại để xóa tài khoản (BR-10 của APP-42). */
  ACCOUNT_DELETION_OTP_SENT,
  /** Xác thực lại sai khi xóa tài khoản (MSG-42-12). */
  ACCOUNT_DELETION_REAUTH_FAILED,
  /** Yêu cầu xóa tài khoản, bắt đầu chờ xóa (A3 của APP-42). */
  ACCOUNT_DELETION_REQUESTED,
  /** Gửi mã để yêu cầu bản sao dữ liệu (ADM-24 A2). */
  DATA_EXPORT_OTP_SENT,
  /** Đã nhận yêu cầu bản sao dữ liệu (ADM-24 A2). */
  DATA_EXPORT_REQUESTED;

  /** Các lần đăng nhập thất bại tính vào ngưỡng theo IP / thiết bị (BR-13). */
  public static final List<SecurityEventType> COUNTED_FAILURES =
      List.of(LOGIN_FAILED, LOGIN_PASSWORD_LOCKED);
}
