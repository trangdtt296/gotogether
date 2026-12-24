// GENERATED FILE – không sửa tay. Nguồn: contracts/permissions/admin-roles.json. Chạy: node scripts/gen-permissions.mjs

/** Vai trò Web admin (ADM-23, QĐ-63). Trùng giá trị cột admin_account.role. */
export type AdminRole = "ADMIN" | "CONTENT" | "MODERATOR" | "SPONSOR" | "SHOP_STAFF" | "TICKET_STAFF";

export const ADMIN_ROLES: readonly AdminRole[] = ["ADMIN", "CONTENT", "MODERATOR", "SPONSOR", "SHOP_STAFF", "TICKET_STAFF"];

export const ROLE_LABEL: Record<AdminRole, string> = {
  ADMIN: "Quản trị",
  CONTENT: "Nội dung",
  MODERATOR: "Kiểm duyệt",
  SPONSOR: "Tài trợ",
  SHOP_STAFF: "Nhân viên quán",
  TICKET_STAFF: "Nhân viên soát vé",
};

/** Vai trò có toàn quyền. */
export const FULL_ACCESS_ROLES: readonly AdminRole[] = ["ADMIN"];

/** Vai trò giới hạn: không xem dữ liệu cá nhân người dùng (ADM-23 BR-01). */
export const LIMITED_ROLES: readonly AdminRole[] = ["SHOP_STAFF", "TICKET_STAFF"];

/** Quyền của từng vai trò (vai trò toàn quyền để rỗng). */
export const ROLE_PERMISSIONS: Record<AdminRole, readonly string[]> = {
  ADMIN: [],
  CONTENT: ["ADM-02:VIEW", "ADM-03", "ADM-04", "ADM-05", "ADM-06", "ADM-07", "ADM-18:VIEW", "ADM-20", "ADM-21"],
  MODERATOR: ["ADM-02:VIEW", "ADM-15", "ADM-16", "ADM-17", "ADM-27"],
  SPONSOR: ["ADM-08", "ADM-09", "ADM-10"],
  SHOP_STAFF: ["ADM-09:SCAN"],
  TICKET_STAFF: ["ADM-14:SCAN"],
};
