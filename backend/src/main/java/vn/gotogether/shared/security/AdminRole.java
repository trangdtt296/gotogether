// GENERATED FILE – không sửa tay. Nguồn: contracts/permissions/admin-roles.json. Chạy: node scripts/gen-permissions.mjs
package vn.gotogether.shared.security;

import java.util.Set;

/**
 * Vai trò Web admin và quyền theo bảng vai trò của ADM-23 (QĐ-63). Mỗi tài khoản đúng 1 vai trò
 * (ADM-23 BR-01). Tên enum trùng giá trị cột {@code admin_account.role}.
 *
 * <p>Quyền là mã màn hình ADM-xx; quyền hẹp hơn thêm hậu tố, ví dụ {@code ADM-18:VIEW} (chỉ xem),
 * {@code ADM-09:SCAN} (chỉ trang Quét voucher). API khai báo quyền cần có bằng {@link
 * RequiresPermission}.
 */
public enum AdminRole {
  /** Toàn quyền, gồm cả ADM-24, ADM-25, ADM-26 (chưa có trong bảng ADM-23, tạm cho Quản trị). */
  ADMIN("Quản trị", true, false, Set.of()),
  CONTENT("Nội dung", false, false, Set.of("ADM-02:VIEW", "ADM-03", "ADM-04", "ADM-05", "ADM-06", "ADM-07", "ADM-18:VIEW", "ADM-20", "ADM-21")),
  MODERATOR("Kiểm duyệt", false, false, Set.of("ADM-02:VIEW", "ADM-15", "ADM-16", "ADM-17", "ADM-27")),
  SPONSOR("Tài trợ", false, false, Set.of("ADM-08", "ADM-09", "ADM-10")),
  /** Chỉ quét / nhập mã voucher của đúng nhà tài trợ được gắn (QĐ-63). */
  SHOP_STAFF("Nhân viên quán", false, true, Set.of("ADM-09:SCAN")),
  /** Chỉ soát vé sự kiện được phân công – phát triển sau (QĐ-65, ADM-23 BR-04). */
  TICKET_STAFF("Nhân viên soát vé", false, true, Set.of("ADM-14:SCAN"));

  private final String label;
  private final boolean fullAccess;
  private final boolean limited;
  private final Set<String> permissions;

  AdminRole(String label, boolean fullAccess, boolean limited, Set<String> permissions) {
    this.label = label;
    this.fullAccess = fullAccess;
    this.limited = limited;
    this.permissions = permissions;
  }

  /** Tên hiển thị của vai trò. */
  public String label() {
    return label;
  }

  /**
   * Có quyền {@code permission} không. Quyền đầy đủ {@code ADM-xx} bao gồm mọi quyền hẹp {@code
   * ADM-xx:...}.
   */
  public boolean has(String permission) {
    if (fullAccess) {
      return true;
    }
    if (permissions.contains(permission)) {
      return true;
    }
    int colon = permission.indexOf(':');
    return colon > 0 && permissions.contains(permission.substring(0, colon));
  }

  /** Vai trò giới hạn: không xem dữ liệu cá nhân người dùng (ADM-23 BR-01). */
  public boolean isLimited() {
    return limited;
  }
}
