package vn.gotogether.shared.web;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.MDC;
import org.springframework.beans.TypeMismatchException;
import org.springframework.context.MessageSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.resource.NoResourceFoundException;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;

/**
 * Trả mọi lỗi dạng RFC 9457 ProblemDetail. Luôn có thuộc tính {@code code}: mã MSG của SRS (lỗi
 * nghiệp vụ, app / web hiện đúng thông báo) hoặc mã kỹ thuật {@link ErrorCode} ({@code ERR_…}); và
 * {@code requestId} để tra log.
 */
@Slf4j
@RestControllerAdvice
@RequiredArgsConstructor
public class GlobalExceptionHandler {

  private static final Locale VI = Locale.forLanguageTag("vi");
  private final MessageSource messageSource;

  @ExceptionHandler(BusinessException.class)
  ProblemDetail handleBusiness(BusinessException ex) {
    String code = ex.getMsgCode().code();
    // Không truyền args cho MessageSource: chỗ trống của MSG là {tên}, không phải {0} (QĐ-47).
    String detail = fillParams(messageSource.getMessage(code, null, code, VI), ex.getParams());
    ProblemDetail pd = problem(ex.getStatus(), detail, code);
    if (!ex.getParams().isEmpty()) {
      pd.setProperty("params", ex.getParams());
    }
    return pd;
  }

  static String fillParams(String template, Map<String, Object> params) {
    String result = template;
    for (Map.Entry<String, Object> e : params.entrySet()) {
      result = result.replace("{" + e.getKey() + "}", String.valueOf(e.getValue()));
    }
    return result;
  }

  @ExceptionHandler(ApiException.class)
  ProblemDetail handleApi(ApiException ex) {
    ErrorCode code = ex.getErrorCode();
    return problem(code.status(), ex.getMessage(), code.code());
  }

  @ExceptionHandler(MethodArgumentNotValidException.class)
  ProblemDetail handleValidation(MethodArgumentNotValidException ex) {
    List<Map<String, String>> errors =
        ex.getBindingResult().getFieldErrors().stream()
            .map(
                e ->
                    Map.of(
                        "field", e.getField(),
                        "message", String.valueOf(e.getDefaultMessage())))
            .toList();
    ProblemDetail pd = problem(ErrorCode.VALIDATION);
    pd.setProperty("errors", errors);
    return pd;
  }

  /**
   * JSON hỏng, giá trị sai kiểu (vd enum không có), tham số đường dẫn / query sai kiểu. Hai loại
   * này không phải {@link ErrorResponse} nên phải bắt riêng, nếu không sẽ thành 500.
   */
  @ExceptionHandler({HttpMessageNotReadableException.class, TypeMismatchException.class})
  ProblemDetail handleUnreadable(Exception ex) {
    return problem(ErrorCode.BAD_REQUEST);
  }

  @ExceptionHandler(AccessDeniedException.class)
  ProblemDetail handleAccessDenied(AccessDeniedException ex) {
    return problem(ErrorCode.FORBIDDEN);
  }

  @ExceptionHandler(NoResourceFoundException.class)
  ProblemDetail handleNoResource(NoResourceFoundException ex) {
    return problem(
        ErrorCode.NOT_FOUND.status(), "Không tìm thấy đường dẫn.", ErrorCode.NOT_FOUND.code());
  }

  @ExceptionHandler(Exception.class)
  ProblemDetail handleOther(Exception ex, HttpServletRequest request) {
    if (ex instanceof ErrorResponse errorResponse) {
      // Lỗi chuẩn của Spring MVC (sai method, thiếu tham số, JSON hỏng…): giữ nguyên mã HTTP và
      // nội dung, thêm code để app / web xử lý như mọi lỗi khác.
      ProblemDetail pd = errorResponse.getBody();
      pd.setProperty("code", ErrorCode.fromStatus(pd.getStatus()).code());
      String requestId = MDC.get(RequestIdFilter.MDC_KEY);
      if (requestId != null) {
        pd.setProperty("requestId", requestId);
      }
      return pd;
    }
    // KAN-20: lỗi 5xx ghi mức ERROR kèm requestId (MDC), method, đường dẫn (không có query) để
    // cảnh báo theo log và tra lỗi; không ghi body vì có thể chứa mật khẩu, OTP, token
    log.error("Lỗi không mong đợi {} {}", request.getMethod(), request.getRequestURI(), ex);
    return problem(ErrorCode.INTERNAL);
  }

  private ProblemDetail problem(ErrorCode code) {
    return problem(code.status(), code.defaultDetail(), code.code());
  }

  private ProblemDetail problem(HttpStatus status, String detail, String code) {
    ProblemDetail pd = ProblemDetail.forStatusAndDetail(status, detail);
    pd.setProperty("code", code);
    String requestId = MDC.get(RequestIdFilter.MDC_KEY);
    if (requestId != null) {
      pd.setProperty("requestId", requestId);
    }
    return pd;
  }
}
