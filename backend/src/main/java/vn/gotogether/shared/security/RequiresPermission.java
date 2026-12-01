package vn.gotogether.shared.security;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * API cần một trong các quyền đã liệt kê (vai trò admin – ADM-23, QĐ-63). Phần kiểm tra quyền
 * (aspect + bảng permission) làm ở task nền tảng xác thực KAN-15.
 */
@Documented
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
public @interface RequiresPermission {
  String[] value();
}
