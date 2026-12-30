export const auditQueryKeys = {
  all: ["admin", "audit-logs"] as const,
  filters: ["admin", "audit-logs", "filters"] as const,
};

/** Tên hiển thị của mã thao tác / loại đối tượng; mã chưa có tên thì hiện nguyên mã. */
export const ACTION_LABELS: Record<string, string> = {
  ADMIN_LOGIN_SUCCESS: "Đăng nhập",
  ADMIN_LOGIN_FAILED: "Đăng nhập thất bại",
  ADMIN_LOGIN_LOCK_STARTED: "Khóa tạm đăng nhập",
  ADMIN_PASSWORD_RESET_REQUESTED: "Yêu cầu đặt lại mật khẩu",
  ADMIN_PASSWORD_SET: "Đặt mật khẩu",
  ADMIN_PASSWORD_CHANGED: "Đổi mật khẩu",
  ADMIN_TOTP_ENABLED: "Bật xác thực 2 bước",
  ADMIN_ACCOUNT_CREATE: "Mời tài khoản quản trị",
  ADMIN_ACCOUNT_LOCK: "Khóa tài khoản quản trị",
  ADMIN_ACCOUNT_UNLOCK: "Mở khóa tài khoản quản trị",
  ADMIN_ACCOUNT_ROLE_CHANGE: "Đổi vai trò quản trị",
  ADMIN_ACCOUNT_INVITE_RESEND: "Gửi lại lời mời",
  ADMIN_ACCOUNT_DELETE: "Xóa tài khoản quản trị",
  CITY_CREATE: "Thêm thành phố",
  CITY_UPDATE: "Sửa thành phố",
  CITY_BOUNDARY_UPDATE: "Đổi vùng thành phố",
  CITY_DELETE: "Xóa thành phố",
  LEGAL_DOCUMENT_PUBLISH: "Đăng phiên bản điều khoản",
  LEGAL_DOCUMENT_CANCEL: "Hủy lịch điều khoản",
  MISSION_CLONE: "Nhân bản nhiệm vụ",
  MISSION_UPDATE: "Sửa nhiệm vụ đã lên lịch / phát hành",
  MISSION_ARCHIVE: "Lưu trữ nhiệm vụ",
  MISSION_DELETE: "Xóa nhiệm vụ",
  MISSION_SCHEDULE_UPDATE: "Sửa lịch nhiệm vụ",
  REPORT_HIDE_PHOTO: "Ẩn ảnh bị báo cáo",
  REPORT_CANCEL_COMPLETION: "Hủy lượt hoàn thành",
  REPORT_DISMISS: "Đóng báo cáo, không xử lý vi phạm",
  REPORT_MOVE_PHOTO_REMOVAL: "Chuyển sang yêu cầu gỡ ảnh",
  USER_LOCK: "Khóa tài khoản người dùng",
  USER_UNLOCK: "Mở khóa tài khoản người dùng",
  USER_BIRTH_DATE_UPDATE: "Sửa ngày sinh người dùng",
  USER_DATA_EXPORT_SEND: "Gửi bản sao dữ liệu người dùng",
  GROUP_RENAME: "Đặt lại tên nhóm",
  GROUP_AVATAR_HIDE: "Ẩn ảnh nhóm",
  SEASON_CREATE: "Tạo mùa",
  SEASON_UPDATE: "Sửa mùa",
  SEASON_DELETE: "Xóa mùa",
  SEASON_PUBLISH: "Công bố mùa",
  SEASON_CANCEL: "Hủy mùa",
  SEASON_FINALIZE: "Chốt bảng xếp hạng",
  SEASON_POSTER_OPEN: "Mở poster cuối mùa",
  POSTER_TEMPLATE_CREATE: "Thêm mẫu poster",
  POSTER_TEMPLATE_UPDATE: "Sửa mẫu poster",
  POSTER_TEMPLATE_ENABLE: "Bật mẫu poster",
  POSTER_TEMPLATE_DISABLE: "Tắt mẫu poster",
  POSTER_TEMPLATE_DELETE: "Xóa mẫu poster",
  STAMP_ICON_CREATE: "Thêm hình tem",
  STAMP_ICON_UPDATE: "Sửa hình tem",
  STAMP_ICON_ENABLE: "Bật hình tem",
  STAMP_ICON_DISABLE: "Tắt hình tem",
  STAMP_ICON_DELETE: "Xóa hình tem",
  BADGE_CREATE: "Thêm huy hiệu",
  BADGE_DELETE: "Xóa huy hiệu",
  BADGE_UPDATE: "Sửa huy hiệu",
  NOTIFICATION_SEND: "Gửi thông báo đẩy",
  SYSTEM_PARAMETER_UPDATE: "Đổi tham số",
  WORD_LIST_UPDATE: "Sửa danh sách từ",
  AUDIT_LOG_EXPORT: "Xuất nhật ký",
};

export const TARGET_LABELS: Record<string, string> = {
  ADMIN_ACCOUNT: "Tài khoản quản trị",
  CITY: "Thành phố",
  LEGAL_DOCUMENT_VERSION: "Điều khoản",
  MISSION: "Nhiệm vụ",
  PROPOSAL: "Đề xuất",
  REPORT: "Báo cáo",
  APP_USER: "Người dùng",
  PLAYER_GROUP: "Nhóm",
  MISSION_COMPLETION: "Lượt hoàn thành",
  MISSION_SCHEDULE: "Lịch nhiệm vụ",
  SEASON: "Mùa chơi",
  POSTER_TEMPLATE: "Mẫu poster",
  STAMP_ICON: "Hình tem",
  BADGE: "Huy hiệu",
  NOTIFICATION_CAMPAIGN: "Thông báo đẩy",
  SYSTEM_PARAMETER: "Tham số",
  WORD_LIST: "Danh sách từ",
  AUDIT_LOG: "Nhật ký",
};

const WORD_LIST_NAMES: Record<string, string> = {
  BANNED_WORD: "Từ cấm",
  RESERVED_USERNAME: "Tên đăng nhập dành riêng",
};

export const actionLabel = (code: string) => ACTION_LABELS[code] ?? code;

export const targetTypeLabel = (code: string) => TARGET_LABELS[code] ?? code;

/** Đối tượng = tên (nếu biết) hoặc loại + mã. */
export function targetText(row: {
  targetType?: string | null;
  targetId?: string | null;
  targetName?: string | null;
}): string {
  if (row.targetName) return row.targetName.replace(/\s*\([^)]*(APP|ADM|MSG)-[^)]*\)/g, "");
  if (row.targetType === "WORD_LIST") return WORD_LIST_NAMES[row.targetId ?? ""] ?? "Danh sách từ";
  if (!row.targetType) return "—";
  return [targetTypeLabel(row.targetType), row.targetId && `#${row.targetId}`]
    .filter(Boolean)
    .join(" ");
}
