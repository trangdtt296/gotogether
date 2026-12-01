/**
 * Phân quyền Web admin (ADM-23, QĐ-63). Bảng vai trò / quyền sinh từ
 * `contracts/permissions/admin-roles.json` (`node scripts/gen-permissions.mjs`), dùng chung với
 * `AdminRole.java` ở backend. Web chỉ dùng để ẩn menu; máy chủ luôn kiểm tra lại quyền.
 */
import {
  type AdminRole,
  FULL_ACCESS_ROLES,
  LIMITED_ROLES,
  ROLE_PERMISSIONS,
} from "./roles.generated";

export { type AdminRole, ADMIN_ROLES, ROLE_LABEL } from "./roles.generated";

/** Vai trò giới hạn: không xem dữ liệu cá nhân người dùng (ADM-23 BR-01). */
export function isLimitedRole(role: AdminRole): boolean {
  return LIMITED_ROLES.includes(role);
}

/** Vai trò có quyền `permission` không; quyền đầy đủ `ADM-xx` gồm mọi quyền hẹp `ADM-xx:...`. */
export function hasPermission(role: AdminRole, permission: string): boolean {
  if (FULL_ACCESS_ROLES.includes(role)) return true;
  const granted = ROLE_PERMISSIONS[role];
  if (granted.includes(permission)) return true;
  const colon = permission.indexOf(":");
  return colon > 0 && granted.includes(permission.slice(0, colon));
}

/** Vai trò thấy mục menu (màn hình `code`) khi có quyền đầy đủ hoặc một quyền hẹp của màn đó. */
export function canSeeScreen(role: AdminRole, code: string): boolean {
  if (FULL_ACCESS_ROLES.includes(role)) return true;
  return ROLE_PERMISSIONS[role].some((p) => p === code || p.startsWith(`${code}:`));
}

/** Menu trái chỉ còn các mục vai trò được dùng; bỏ nhóm rỗng. */
export function menuForRole(role: AdminRole): MenuGroup[] {
  return ADMIN_MENU.map((group) => ({
    ...group,
    items: group.items.filter((item) => canSeeScreen(role, item.code)),
  })).filter((group) => group.items.length > 0);
}

export interface MenuItem {
  code: string; // mã màn hình SRS
  label: string;
  href: string;
  deferred?: boolean; // Phát triển sau (QĐ-65)
}

export interface MenuGroup {
  label: string;
  items: MenuItem[];
}

/** Menu trái theo mockup admin (5 nhóm). Lọc theo vai trò bằng `menuForRole`. */
export const ADMIN_MENU: MenuGroup[] = [
  {
    label: "Tổng quan",
    items: [{ code: "ADM-02", label: "Dashboard go/kill", href: "/dashboard" }],
  },
  {
    label: "Nhiệm vụ",
    items: [
      { code: "ADM-03", label: "Kho nhiệm vụ", href: "/missions" },
      { code: "ADM-05", label: "Lịch phát hành tuần", href: "/schedule" },
      { code: "ADM-06", label: "Đề xuất nhiệm vụ", href: "/proposals" },
    ],
  },
  {
    label: "Tài trợ",
    items: [
      { code: "ADM-08", label: "Nhà tài trợ", href: "/sponsors" },
      { code: "ADM-09", label: "Voucher", href: "/vouchers" },
      { code: "ADM-10", label: "Báo cáo nhà tài trợ", href: "/sponsor-reports" },
      { code: "ADM-11", label: "Gói Premium", href: "/premium", deferred: true },
      { code: "ADM-12", label: "Sự kiện chung kết", href: "/finals", deferred: true },
      { code: "ADM-13", label: "Đơn hàng", href: "/orders", deferred: true },
      { code: "ADM-14", label: "Soát vé", href: "/tickets/scan", deferred: true },
    ],
  },
  {
    label: "Cộng đồng",
    items: [
      { code: "ADM-15", label: "Báo cáo vi phạm", href: "/moderation" },
      { code: "ADM-16", label: "Người dùng", href: "/users" },
      { code: "ADM-17", label: "Nhóm", href: "/groups" },
    ],
  },
  {
    label: "Cấu hình",
    items: [
      { code: "ADM-18", label: "Danh mục", href: "/catalog/cities" },
      { code: "ADM-19", label: "Mùa chơi", href: "/seasons" },
      { code: "ADM-20", label: "Poster và tem", href: "/assets" },
      { code: "ADM-21", label: "Thông báo", href: "/notifications" },
      { code: "ADM-22", label: "Tham số hệ thống", href: "/settings" },
      { code: "ADM-23", label: "Tài khoản quản trị", href: "/admins" },
      { code: "ADM-25", label: "Nhật ký quản trị", href: "/audit-log" },
      { code: "ADM-26", label: "Điều khoản", href: "/legal" },
    ],
  },
];
