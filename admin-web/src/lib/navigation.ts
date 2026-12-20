/**
 * Điều hướng Web admin: menu trái (5 nhóm theo mockup) và màn hình mặc định theo vai trò.
 * Quyền xem từng màn lấy từ `lib/auth/permissions.ts`.
 */
import type { IconName } from "@/components/ui/Icon/icons.generated";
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
  icon: IconName;
  deferred?: boolean; // Phát triển sau (QĐ-65; nhà tài trợ / voucher: quyết định ngày 04/12/2026)
}

export interface MenuGroup {
  label: string;
  items: MenuItem[];
  /** Nhóm chỉ có một mục: hiện thẳng thành một mục ngang hàng nhóm, tên là tên nhóm (không thu gọn). */
  flat?: boolean;
  /** Tạm ẩn khỏi menu trái (phần phát triển sau); đường dẫn vẫn mở được. */
  hidden?: boolean;
}

/** Menu trái theo mockup admin (5 nhóm). Lọc theo vai trò bằng `menuForRole`. */
export const ADMIN_MENU: MenuGroup[] = [
  {
    label: "Tổng quan",
    flat: true,
    items: [{ code: "ADM-02", label: "Dashboard go/kill", href: "/dashboard", icon: "home" }],
  },
  {
    label: "Nhiệm vụ",
    items: [
      { code: "ADM-03", label: "Kho nhiệm vụ", href: "/missions", icon: "pin" },
      { code: "ADM-05", label: "Lịch nhiệm vụ", href: "/schedule", icon: "calendar" },
      { code: "ADM-06", label: "Đề xuất nhiệm vụ", href: "/proposals", icon: "star" },
    ],
  },
  {
    label: "Tài trợ",
    hidden: true,
    items: [
      { code: "ADM-08", label: "Nhà tài trợ", href: "/sponsors", icon: "passport", deferred: true },
      { code: "ADM-09", label: "Voucher", href: "/vouchers", icon: "ticket", deferred: true },
      {
        code: "ADM-10",
        label: "Báo cáo nhà tài trợ",
        href: "/sponsor-reports",
        icon: "leaderboard",
        deferred: true,
      },
      { code: "ADM-11", label: "Gói Premium", href: "/premium", icon: "star", deferred: true },
      {
        code: "ADM-12",
        label: "Sự kiện chung kết",
        href: "/finals",
        icon: "camera",
        deferred: true,
      },
      { code: "ADM-13", label: "Đơn hàng", href: "/orders", icon: "list-bullet", deferred: true },
      { code: "ADM-14", label: "Soát vé", href: "/tickets/scan", icon: "qr", deferred: true },
    ],
  },
  {
    label: "Cộng đồng",
    items: [
      { code: "ADM-15", label: "Báo cáo vi phạm", href: "/moderation", icon: "warning" },
      { code: "ADM-16", label: "Người dùng", href: "/users", icon: "profile" },
      { code: "ADM-17", label: "Nhóm", href: "/groups", icon: "group" },
      { code: "ADM-27", label: "Bảng xếp hạng", href: "/leaderboard", icon: "leaderboard" },
    ],
  },
  {
    label: "Cấu hình",
    items: [
      { code: "ADM-18", label: "Danh mục", href: "/catalog/cities", icon: "list-bullet" },
      { code: "ADM-19", label: "Mùa chơi", href: "/seasons", icon: "flag" },
      { code: "ADM-20", label: "Poster và tem", href: "/assets", icon: "image" },
      { code: "ADM-21", label: "Thông báo", href: "/notifications", icon: "bell" },
      { code: "ADM-23", label: "Tài khoản quản trị", href: "/admins", icon: "lock" },
      { code: "ADM-25", label: "Nhật ký quản trị", href: "/audit-log", icon: "clock" },
      { code: "ADM-26", label: "Điều khoản", href: "/legal", icon: "quote" },
      // Cuối menu: ít mở, đổi luật cho mọi người dùng nên tránh bấm nhầm
      { code: "ADM-22", label: "Tham số hệ thống", href: "/settings", icon: "settings" },
    ],
  },
];

/** ADM-21 mở bằng chuông ở góc trên phải, không nằm trong menu trái. */
export const NOTIFICATION_SCREEN = "ADM-21";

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

export interface Crumb {
  label: string;
  /** Chỉ có ở mục bấm quay lại được. */
  href?: string;
}

/** Trang con không có trong menu: mẫu đường dẫn → tên. */
const SUB_PAGES: [RegExp, string][] = [
  [/^\/missions\/new$/, "Tạo nhiệm vụ"],
  [/^\/missions\/[^/]+$/, "Sửa nhiệm vụ"],
  [/^\/legal\/[^/]+\/new$/, "Tạo phiên bản mới"],
  [/^\/legal\/[^/]+\/drafts\/[^/]+$/, "Sửa bản nháp"],
];

/** Từ trang soạn điều khoản quay lại đúng tab văn bản đang soạn. */
const parentHref = (item: MenuItem, pathname: string) =>
  item.code === "ADM-26" ? `${item.href}?doc=${pathname.split("/")[2]}` : item.href;

/** Đường dẫn đầu trang: nhóm menu / màn hình / trang con. Trang ngoài menu thì rỗng. */
export function breadcrumbsFor(pathname: string): Crumb[] {
  for (const group of ADMIN_MENU) {
    const item = group.items.find((i) => pathname === i.href || pathname.startsWith(`${i.href}/`));
    if (!item) continue;
    const sub = SUB_PAGES.find(([pattern]) => pattern.test(pathname))?.[1];
    return [
      { label: group.label },
      { label: item.label, href: sub ? parentHref(item, pathname) : undefined },
      ...(sub ? [{ label: sub }] : []),
    ];
  }
  return [];
}
