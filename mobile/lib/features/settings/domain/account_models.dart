import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'account_models.freezed.dart';
part 'account_models.g.dart';

/// `GET /app/me/account`: mục "Tài khoản" của APP-42 (STT 2, STT 9).
@freezed
abstract class AccountSummary with _$AccountSummary {
  const factory AccountSummary({
    /// BR-09: có mật khẩu thì "Đổi mật khẩu", chưa có thì "Tạo mật khẩu".
    required bool hasPassword,
    String? username,
    String? email,
  }) = _AccountSummary;

  factory AccountSummary.fromJson(Map<String, dynamic> json) => _$AccountSummaryFromJson(json);
}

/// `POST /app/me/password` (APP-51 AC-04). Xác nhận mật khẩu (V-04) chỉ kiểm tra ở app.
@freezed
abstract class ChangePasswordRequest with _$ChangePasswordRequest {
  const factory ChangePasswordRequest({
    /// Chỉ gửi qua HTTPS, app không lưu.
    required String currentPassword,
    required String newPassword,
    required LoginDevice device,
  }) = _ChangePasswordRequest;

  factory ChangePasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestFromJson(json);
}

/// `GET / PUT /app/me/notification-settings`: 4 công tắc thông báo (APP-42 STT 1, BR-01).
@freezed
abstract class NotificationSettings with _$NotificationSettings {
  const factory NotificationSettings({
    @Default(true) bool newMission,
    @Default(true) bool groupActivity,
    @Default(true) bool proposalBadgeVoucher,
    @Default(true) bool eventTicket,
  }) = _NotificationSettings;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsFromJson(json);
}

/// Bốn công tắc theo thứ tự hiển thị (BR-01); [analyticsValue] cho sự kiện `settings_toggle`.
enum NotificationToggle {
  newMission('Nhiệm vụ mới và nhắc hạn', 'new_mission'),
  groupActivity('Hoạt động của nhóm', 'group_activity'),
  proposalBadgeVoucher('Đề xuất, huy hiệu, voucher', 'proposal_badge_voucher'),
  eventTicket('Sự kiện và vé', 'event_ticket');

  NotificationToggle(this.label, this.analyticsValue);

  final String label;
  final String analyticsValue;

  bool valueOf(NotificationSettings s) => switch (this) {
    newMission => s.newMission,
    groupActivity => s.groupActivity,
    proposalBadgeVoucher => s.proposalBadgeVoucher,
    eventTicket => s.eventTicket,
  };

  NotificationSettings apply(NotificationSettings s, bool value) => switch (this) {
    newMission => s.copyWith(newMission: value),
    groupActivity => s.copyWith(groupActivity: value),
    proposalBadgeVoucher => s.copyWith(proposalBadgeVoucher: value),
    eventTicket => s.copyWith(eventTicket: value),
  };
}
