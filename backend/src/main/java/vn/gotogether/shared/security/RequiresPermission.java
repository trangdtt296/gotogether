package vn.gotogether.shared.security;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * API cần một trong các quyền đã liệt kê (vai trò admin – ADM-23, QĐ-63). Quyền là mã màn hình, ví
 * dụ {@code @RequiresPermission("ADM-03")} hoặc {@code @RequiresPermission({"ADM-18",
 * "ADM-18:VIEW"})}. Bảng vai trò → quyền ở {@link AdminRole}; {@link PermissionInterceptor} kiểm
 * tra.
 */
@Documented
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
public @interface RequiresPermission {
  String[] value();
}
