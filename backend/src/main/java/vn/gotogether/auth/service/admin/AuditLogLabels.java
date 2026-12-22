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
          Map.entry("SEASON_CREATE", "Tạo mùa"),
          Map.entry("SEASON_UPDATE", "Sửa mùa"),
          Map.entry("SEASON_PUBLISH", "Công bố mùa"),
          Map.entry("SEASON_CANCEL", "Hủy mùa"),
          Map.entry("SEASON_DELETE", "Xóa mùa"),
          Map.entry("SEASON_FINALIZE", "Chốt bảng xếp hạng"),
          Map.entry("SEASON_POSTER_OPEN", "Mở poster cuối mùa"),
          Map.entry("SYSTEM_PARAMETER_UPDATE", "Đổi tham số"),
          Map.entry("WORD_LIST_UPDATE", "Sửa danh sách từ"),
          Map.entry("AUDIT_LOG_EXPORT", "Xuất nhật ký"));

  private static final Map<String, String> TARGETS =
      Map.of(
          "ADMIN_ACCOUNT", "Tài khoản quản trị",
          "CITY", "Thành phố",
          "LEGAL_DOCUMENT_VERSION", "Điều khoản",
          "MISSION", "Nhiệm vụ",
          "PROPOSAL", "Đề xuất",
          "MISSION_SCHEDULE", "Lịch nhiệm vụ",
          "SEASON", "Mùa chơi",
          "SYSTEM_PARAMETER", "Tham số",
          "WORD_LIST", "Danh sách từ",
          "AUDIT_LOG", "Nhật ký");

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
