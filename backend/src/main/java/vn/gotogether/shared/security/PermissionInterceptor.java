package vn.gotogether.shared.security;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.Arrays;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;
import vn.gotogether.shared.web.ApiPaths;

/**
 * Kiểm tra quyền admin ở máy chủ theo {@link RequiresPermission} (ADM-23, QĐ-63).
 *
 * <p>Đóng mặc định: API dưới {@code /admin} phải khai báo {@link RequiresPermission} hoặc {@link
 * AuthenticatedAccess}; thiếu cả hai thì từ chối (403), tránh quên phân quyền.
 */
public class PermissionInterceptor implements HandlerInterceptor {

  @Override
  public boolean preHandle(
      HttpServletRequest request, HttpServletResponse response, Object handler) {
    if (!(handler instanceof HandlerMethod method)) {
      return true;
    }
    RequiresPermission required = find(method, RequiresPermission.class);
    if (required != null) {
      AdminRole role =
          CurrentPrincipal.adminRole()
              .orElseThrow(() -> new AccessDeniedException("Không phải tài khoản quản trị"));
      if (Arrays.stream(required.value()).noneMatch(role::has)) {
        throw new AccessDeniedException("Thiếu quyền " + String.join(", ", required.value()));
      }
      return true;
    }
    if (isAdminPath(request) && find(method, AuthenticatedAccess.class) == null) {
      throw new AccessDeniedException("API quản trị chưa khai báo quyền");
    }
    return true;
  }

  private static boolean isAdminPath(HttpServletRequest request) {
    String path = request.getRequestURI().substring(request.getContextPath().length());
    return path.equals(ApiPaths.ADMIN) || path.startsWith(ApiPaths.ADMIN + "/");
  }

  private static <A extends java.lang.annotation.Annotation> A find(
      HandlerMethod method, Class<A> type) {
    A onMethod = AnnotatedElementUtils.findMergedAnnotation(method.getMethod(), type);
    return onMethod != null
        ? onMethod
        : AnnotatedElementUtils.findMergedAnnotation(method.getBeanType(), type);
  }
}
