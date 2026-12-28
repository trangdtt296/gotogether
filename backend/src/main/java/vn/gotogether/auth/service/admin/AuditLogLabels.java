package vn.gotogether.auth.service.admin;

import java.util.Arrays;
import java.util.Map;
import vn.gotogether.shared.security.AdminRole;

/**
 * Tên tiếng Việt cho file CSV của ADM-25 (A2), giống màn hình
 * (admin-web/src/features/audit/labels.ts). Mã chưa có tên thì giữ nguyên mã.
 */
final class AuditLogLabels {

  private static final Map<String, String> ACTIONS =
      Map.ofEntries(
          Map.entry("ADMIN_LOGIN_SUCCESS", "Đăng nhập"),
          Map.entry("ADMIN_LOGIN_FAILED", "Đăng nhập thất bại"),
          Map.entry("ADMIN_LOGIN_LOCK_STARTED", "Khóa tạm đăng nhập"),
          Map.entry("ADMIN_PASSWORD_RESET_REQUESTED", "Yêu cầu đặt lại mật khẩu"),
          Map.entry("ADMIN_PASSWORD_SET", "Đặt mật khẩu"),
          Map.entry("ADMIN_PASSWORD_CHANGED", "Đổi mật khẩu"),
          Map.entry("ADMIN_TOTP_ENABLED", "Bật xác thực 2 bước"),
          Map.entry("ADMIN_ACCOUNT_CREATE", "Thêm tài khoản quản trị"),
          Map.entry("ADMIN_ACCOUNT_LOCK", "Khóa tài khoản quản trị"),
          Map.entry("ADMIN_ACCOUNT_UNLOCK", "Mở khóa tài khoản quản trị"),
          Map.entry("ADMIN_ACCOUNT_ROLE_CHANGE", "Đổi vai trò quản trị"),
          Map.entry("ADMIN_ACCOUNT_INVITE_RESEND", "Gửi lại lời mời quản trị"),
          Map.entry("ADMIN_ACCOUNT_DELETE", "Xóa lời mời quản trị"),
          Map.entry("CITY_CREATE", "Thêm thành phố"),
          Map.entry("CITY_UPDATE", "Sửa thành phố"),
          Map.entry("CITY_BOUNDARY_UPDATE", "Đổi vùng thành phố"),
          Map.entry("CITY_DELETE", "Xóa thành phố"),
          Map.entry("LEGAL_DOCUMENT_PUBLISH", "Đăng phiên bản điều khoản"),
          Map.entry("LEGAL_DOCUMENT_CANCEL", "Hủy lịch điều khoản"),
          Map.entry("MISSION_CLONE", "Nhân bản nhiệm vụ"),
          Map.entry("MISSION_UPDATE", "Sửa nhiệm vụ đã lên lịch / phát hành"),
          Map.entry("MISSION_ARCHIVE", "Lưu trữ nhiệm vụ"),
          Map.entry("MISSION_DELETE", "Xóa nhiệm vụ"),
          Map.entry("MISSION_SCHEDULE_UPDATE", "Sửa lịch nhiệm vụ"),
          Map.entry("PROPOSAL_APPROVED", "Duyệt đề xuất"),
          Map.entry("PROPOSAL_NEEDS_INFO", "Yêu cầu bổ sung đề xuất"),
          Map.entry("PROPOSAL_REJECTED", "Từ chối đề xuất"),
          Map.entry("REPORT_HIDE_PHOTO", "Ẩn ảnh bị báo cáo"),
          Map.entry("REPORT_CANCEL_COMPLETION", "Hủy lượt hoàn thành"),
          Map.entry("REPORT_DISMISS", "Đóng báo cáo, không xử lý vi phạm"),
          Map.entry("REPORT_MOVE_PHOTO_REMOVAL", "Chuyển sang yêu cầu gỡ ảnh"),
          Map.entry("USER_LOCK", "Khóa tài khoản người dùng"),
          Map.entry("USER_UNLOCK", "Mở khóa tài khoản người dùng"),
          Map.entry("USER_BIRTH_DATE_UPDATE", "Sửa ngày sinh người dùng"),
          Map.entry("GROUP_RENAME", "Đặt lại tên nhóm"),
          Map.entry("GROUP_AVATAR_HIDE", "Ẩn ảnh nhóm"),
          Map.entry("SEASON_CREATE", "Tạo mùa"),
          Map.entry("SEASON_UPDATE", "Sửa mùa"),
          Map.entry("SEASON_PUBLISH", "Công bố mùa"),
          Map.entry("SEASON_CANCEL", "Hủy mùa"),
          Map.entry("SEASON_DELETE", "Xóa mùa"),
          Map.entry("SEASON_FINALIZE", "Chốt bảng xếp hạng"),
          Map.entry("SEASON_POSTER_OPEN", "Mở poster cuối mùa"),
          Map.entry("POSTER_TEMPLATE_CREATE", "Thêm mẫu poster"),
          Map.entry("POSTER_TEMPLATE_UPDATE", "Sửa mẫu poster"),
          Map.entry("POSTER_TEMPLATE_ENABLE", "Bật mẫu poster"),
          Map.entry("POSTER_TEMPLATE_DISABLE", "Tắt mẫu poster"),
          Map.entry("POSTER_TEMPLATE_DELETE", "Xóa mẫu poster"),
          Map.entry("STAMP_ICON_CREATE", "Thêm hình tem"),
          Map.entry("STAMP_ICON_UPDATE", "Sửa hình tem"),
          Map.entry("STAMP_ICON_ENABLE", "Bật hình tem"),
          Map.entry("STAMP_ICON_DISABLE", "Tắt hình tem"),
          Map.entry("STAMP_ICON_DELETE", "Xóa hình tem"),
          Map.entry("BADGE_CREATE", "Thêm huy hiệu"),
          Map.entry("BADGE_DELETE", "Xóa huy hiệu"),
          Map.entry("BADGE_UPDATE", "Sửa huy hiệu"),
          Map.entry("NOTIFICATION_SEND", "Gửi thông báo đẩy"),
          Map.entry("SYSTEM_PARAMETER_UPDATE", "Đổi tham số"),
          Map.entry("WORD_LIST_UPDATE", "Sửa danh sách từ"),
          Map.entry("AUDIT_LOG_EXPORT", "Xuất nhật ký"));

  private static final Map<String, String> TARGETS =
      Map.ofEntries(
          Map.entry("ADMIN_ACCOUNT", "Tài khoản quản trị"),
          Map.entry("CITY", "Thành phố"),
          Map.entry("LEGAL_DOCUMENT_VERSION", "Điều khoản"),
          Map.entry("MISSION", "Nhiệm vụ"),
          Map.entry("PROPOSAL", "Đề xuất"),
          Map.entry("REPORT", "Báo cáo"),
          Map.entry("APP_USER", "Người dùng"),
          Map.entry("PLAYER_GROUP", "Nhóm"),
          Map.entry("MISSION_COMPLETION", "Lượt hoàn thành"),
          Map.entry("MISSION_SCHEDULE", "Lịch nhiệm vụ"),
          Map.entry("SEASON", "Mùa chơi"),
          Map.entry("POSTER_TEMPLATE", "Mẫu poster"),
          Map.entry("STAMP_ICON", "Hình tem"),
          Map.entry("BADGE", "Huy hiệu"),
          Map.entry("NOTIFICATION_CAMPAIGN", "Thông báo đẩy"),
          Map.entry("SYSTEM_PARAMETER", "Tham số"),
          Map.entry("WORD_LIST", "Danh sách từ"),
          Map.entry("AUDIT_LOG", "Nhật ký"));

  private AuditLogLabels() {}

  static String action(String code) {
    return code == null ? null : ACTIONS.getOrDefault(code, code);
  }

  static String targetType(String code) {
    return code == null ? null : TARGETS.getOrDefault(code, code);
  }

  static String role(String code) {
    return Arrays.stream(AdminRole.values())
        .filter(r -> r.name().equals(code))
        .map(AdminRole::label)
        .findFirst()
        .orElse(code);
  }
}
