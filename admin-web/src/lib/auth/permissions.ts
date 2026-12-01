/** Vai trò Web admin (ADM-23, QĐ-63). */
export type AdminRole =
  | "ADMIN"
  | "CONTENT"
  | "MODERATOR"
  | "SPONSOR"
  | "STORE_STAFF"
  | "TICKET_STAFF";

export const ROLE_LABEL: Record<AdminRole, string> = {
  ADMIN: "Quản trị",
  CONTENT: "Nội dung",
  MODERATOR: "Kiểm duyệt",
  SPONSOR: "Tài trợ",
  STORE_STAFF: "Nhân viên quán",
  TICKET_STAFF: "Nhân viên soát vé",
};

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

/** Menu trái theo mockup admin (5 nhóm). Lọc theo vai trò làm ở KAN-15. */
export const ADMIN_MENU: MenuGroup[] = [
  { label: "Tổng quan", items: [{ code: "ADM-02", label: "Dashboard go/kill", href: "/dashboard" }] },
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
