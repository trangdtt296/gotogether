package vn.gotogether.shared.error;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;
import lombok.Getter;
import org.springframework.http.HttpStatus;

/**
 * Lỗi nghiệp vụ gắn với một mã thông báo của SRS.
 *
 * <p>Nội dung MSG có chỗ trống dạng {@code {số phút}}, {@code {n}} (msg-catalog). Giá trị lấy theo
 * tham số đang áp dụng (QĐ-47), truyền bằng {@link #param(String, Object)}; tên tham số ghi đúng
 * như trong ngoặc nhọn của MSG. API trả lại trong thuộc tính {@code params} của ProblemDetail để
 * app / web tự điền.
 *
 * <pre>
 * throw new BusinessException(MsgCode.MSG_03_04, HttpStatus.LOCKED)
 *     .param("số lần tối đa", 5)
 *     .param("số phút", 15);
 * </pre>
 */
@Getter
public class BusinessException extends RuntimeException {

  private final MsgCode msgCode;
  private final HttpStatus status;
  private final Map<String, Object> params = new LinkedHashMap<>();

  public BusinessException(MsgCode msgCode, HttpStatus status) {
    super(msgCode.code());
    this.msgCode = msgCode;
    this.status = status;
  }

  public BusinessException(MsgCode msgCode) {
    this(msgCode, HttpStatus.BAD_REQUEST);
  }

  /** Thêm giá trị cho một chỗ trống trong nội dung MSG. */
  public BusinessException param(String name, Object value) {
    params.put(name, value);
    return this;
  }

  public Map<String, Object> getParams() {
    return Collections.unmodifiableMap(params);
  }
}
