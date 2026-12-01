package vn.gotogether.shared.web;

import java.util.List;
import java.util.Locale;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.MDC;
import org.springframework.context.MessageSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.resource.NoResourceFoundException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.NotFoundException;

/**
 * Trả mọi lỗi dạng RFC 9457 ProblemDetail, thêm thuộc tính {@code code} = mã MSG của SRS để app /
 * web hiện đúng thông báo, và {@code requestId} để tra log.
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
    String detail = messageSource.getMessage(code, ex.getArgs(), code, VI);
    return problem(ex.getStatus(), detail, code);
  }

  @ExceptionHandler(NotFoundException.class)
  ProblemDetail handleNotFound(NotFoundException ex) {
    return problem(HttpStatus.NOT_FOUND, ex.getMessage(), null);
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
    ProblemDetail pd = problem(HttpStatus.BAD_REQUEST, "Dữ liệu không hợp lệ.", null);
    pd.setProperty("errors", errors);
    return pd;
  }

  @ExceptionHandler(AccessDeniedException.class)
  ProblemDetail handleAccessDenied(AccessDeniedException ex) {
    return problem(HttpStatus.FORBIDDEN, "Bạn không có quyền thực hiện thao tác này.", null);
  }

  @ExceptionHandler(NoResourceFoundException.class)
  ProblemDetail handleNoResource(NoResourceFoundException ex) {
    return problem(HttpStatus.NOT_FOUND, "Không tìm thấy đường dẫn.", null);
  }

  @ExceptionHandler(Exception.class)
  ProblemDetail handleOther(Exception ex) {
    if (ex instanceof ErrorResponse errorResponse) {
      // Lỗi chuẩn của Spring MVC (sai method, thiếu tham số, JSON hỏng…): giữ nguyên mã HTTP.
      ProblemDetail pd = errorResponse.getBody();
      String requestId = MDC.get(RequestIdFilter.MDC_KEY);
      if (requestId != null) {
        pd.setProperty("requestId", requestId);
      }
      return pd;
    }
    log.error("Lỗi không mong đợi", ex);
    return problem(HttpStatus.INTERNAL_SERVER_ERROR, "Hệ thống đang bận, vui lòng thử lại.", null);
  }

  private ProblemDetail problem(HttpStatus status, String detail, String code) {
    ProblemDetail pd = ProblemDetail.forStatusAndDetail(status, detail);
    if (code != null) {
      pd.setProperty("code", code);
    }
    String requestId = MDC.get(RequestIdFilter.MDC_KEY);
    if (requestId != null) {
      pd.setProperty("requestId", requestId);
    }
    return pd;
  }
}
