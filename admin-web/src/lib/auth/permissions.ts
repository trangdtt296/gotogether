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
