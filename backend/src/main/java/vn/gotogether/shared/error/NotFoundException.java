package vn.gotogether.shared.error;

/** Không tìm thấy dữ liệu (HTTP 404, {@link ErrorCode#NOT_FOUND}). */
public class NotFoundException extends ApiException {

  public NotFoundException(String message) {
    super(ErrorCode.NOT_FOUND, message);
  }
}
