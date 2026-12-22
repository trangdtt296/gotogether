package vn.gotogether.shared.error;

import org.springframework.http.HttpStatus;

/**
 * Mã lỗi kỹ thuật, dùng khi lỗi không ứng với một MSG nào của SRS. Mọi phản hồi lỗi đều có thuộc
 * tính {@code code}: mã MSG ({@link MsgCode}, lỗi nghiệp vụ) hoặc một mã dưới đây.
 *
 * <p>App / web không có nội dung riêng cho các mã này: hiện {@code detail} hoặc thông báo lỗi
 * chung. Danh sách mã ghi trong {@code contracts/openapi/gotogether-api.yaml} (schema {@code
 * Problem}).
 */
public enum ErrorCode {
  /** Yêu cầu sai cú pháp: JSON hỏng, thiếu tham số, sai kiểu, sai method… */
  BAD_REQUEST("ERR_BAD_REQUEST", HttpStatus.BAD_REQUEST, "Yêu cầu không hợp lệ."),
  /** Dữ liệu không qua Bean Validation; chi tiết từng ô trong {@code errors}. */
  VALIDATION("ERR_VALIDATION", HttpStatus.BAD_REQUEST, "Dữ liệu không hợp lệ."),
  FORBIDDEN("ERR_FORBIDDEN", HttpStatus.FORBIDDEN, "Bạn không có quyền thực hiện thao tác này."),
  NOT_FOUND("ERR_NOT_FOUND", HttpStatus.NOT_FOUND, "Không tìm thấy dữ liệu."),
  /** Trạng thái không cho phép thao tác (gọi sai thứ tự bước…), không có MSG riêng. */
  CONFLICT("ERR_CONFLICT", HttpStatus.CONFLICT, "Thao tác không thực hiện được ở trạng thái này."),
  INTERNAL(
      "ERR_INTERNAL", HttpStatus.INTERNAL_SERVER_ERROR, "Hệ thống đang bận, vui lòng thử lại.");

  private final String code;
  private final HttpStatus status;
  private final String defaultDetail;

  ErrorCode(String code, HttpStatus status, String defaultDetail) {
    this.code = code;
    this.status = status;
    this.defaultDetail = defaultDetail;
  }

  public String code() {
    return code;
  }

  public HttpStatus status() {
    return status;
  }

  public String defaultDetail() {
    return defaultDetail;
  }

  /** Mã tương ứng với một mã HTTP của lỗi chuẩn Spring MVC. */
  public static ErrorCode fromStatus(int status) {
    return switch (status) {
      case 403 -> FORBIDDEN;
      case 404 -> NOT_FOUND;
      case 409 -> CONFLICT;
      default -> status >= 500 ? INTERNAL : BAD_REQUEST;
    };
  }
}
