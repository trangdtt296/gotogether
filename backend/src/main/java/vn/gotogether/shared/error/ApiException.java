package vn.gotogether.shared.error;

import lombok.Getter;

/**
 * Lỗi kỹ thuật kèm {@link ErrorCode} (không có MSG trong SRS). Lỗi nghiệp vụ có MSG thì dùng {@link
 * BusinessException}. Không dùng {@code ResponseStatusException}: phản hồi sẽ thiếu {@code code}.
 *
 * <pre>
 * throw new ApiException(ErrorCode.CONFLICT, "Chưa xác thực email ở APP-49");
 * </pre>
 */
@Getter
public class ApiException extends RuntimeException {

  private final ErrorCode errorCode;

  /**
   * @param detail mô tả cho người lập trình / log, cũng trả trong {@code detail}; không chứa dữ
   *     liệu cá nhân, mật khẩu, OTP, token
   */
  public ApiException(ErrorCode errorCode, String detail) {
    super(detail == null ? errorCode.defaultDetail() : detail);
    this.errorCode = errorCode;
  }

  public ApiException(ErrorCode errorCode) {
    this(errorCode, null);
  }
}
