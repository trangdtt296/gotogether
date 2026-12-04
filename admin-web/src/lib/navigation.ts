/**
 * Điều hướng Web admin: menu trái (5 nhóm theo mockup) và màn hình mặc định theo vai trò.
 * Quyền xem từng màn lấy từ `lib/auth/permissions.ts`.
 */
import { type AdminRole, canSeeScreen } from "@/lib/auth/permissions";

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
  deferred?: boolean; // Phát triển sau (QĐ-65; nhà tài trợ / voucher: quyết định ngày 04/12/2026)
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
      { code: "ADM-08", label: "Nhà tài trợ", href: "/sponsors", deferred: true },
      { code: "ADM-09", label: "Voucher", href: "/vouchers", deferred: true },
      { code: "ADM-10", label: "Báo cáo nhà tài trợ", href: "/sponsor-reports", deferred: true },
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

/**
 * Màn hình mặc định sau đăng nhập và khi mở màn không có quyền (ADM-01 BR-06): Quản trị → ADM-02;
 * Nội dung → ADM-03; Kiểm duyệt → ADM-15; Tài trợ → ADM-08; Nhân viên quán → trang Quét voucher
 * (ADM-09); Nhân viên soát vé → ADM-14. Tài trợ, Nhân viên quán, Nhân viên soát vé đều thuộc phần
 * phát triển sau (tài trợ / voucher: quyết định ngày 04/12/2026; soát vé: QĐ-65). Đường dẫn trang
 * Quét voucher chốt lại khi làm voucher (chưa chốt kênh quét của quán).
 */
export const DEFAULT_SCREEN_HREF: Record<AdminRole, string> = {
  ADMIN: "/dashboard",
  CONTENT: "/missions",
  MODERATOR: "/moderation",
  SPONSOR: "/sponsors",
  SHOP_STAFF: "/vouchers/scan",
  TICKET_STAFF: "/tickets/scan",
};
