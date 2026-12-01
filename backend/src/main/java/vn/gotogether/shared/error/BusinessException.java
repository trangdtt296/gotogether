package vn.gotogether.shared.error;

import lombok.Getter;
import org.springframework.http.HttpStatus;

/**
 * Lỗi nghiệp vụ gắn với một mã thông báo của SRS.
 *
 * <pre>throw new BusinessException(MsgCode.MSG_17_03, HttpStatus.UNPROCESSABLE_ENTITY);</pre>
 */
@Getter
public class BusinessException extends RuntimeException {

  private final MsgCode msgCode;
  private final HttpStatus status;
  private final transient Object[] args;

  public BusinessException(MsgCode msgCode, HttpStatus status, Object... args) {
    super(msgCode.code());
    this.msgCode = msgCode;
    this.status = status;
    this.args = args;
  }

  public BusinessException(MsgCode msgCode) {
    this(msgCode, HttpStatus.BAD_REQUEST);
  }
}
