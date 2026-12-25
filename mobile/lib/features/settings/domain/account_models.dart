import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'account_models.freezed.dart';
part 'account_models.g.dart';

/// `GET /app/me/account`: mục "Tài khoản" của APP-42 (STT 2, STT 9).
@freezed
abstract class AccountSummary with _$AccountSummary {
  const factory AccountSummary({
    /// BR-09: có mật khẩu thì hiện "Đổi mật khẩu", chưa có thì không hiện mục mật khẩu.
    required bool hasPassword,
    String? username,
    String? email,

    /// STT 10: đã liên kết Google, email Google đã liên kết.
    @Default(false) bool googleLinked,
    String? googleEmail,

    /// Số liên kết Google / Apple; chưa có mật khẩu và chỉ còn 1 liên kết thì không hủy được (BR-02).
    @Default(0) int identityCount,
  }) = _AccountSummary;

  const AccountSummary._();

  factory AccountSummary.fromJson(Map<String, dynamic> json) => _$AccountSummaryFromJson(json);

  /// A4 bước 2, MSG-42-07: tài khoản chưa có mật khẩu giữ liên kết cuối cùng.
  bool get canUnlinkGoogle => hasPassword || identityCount > 1;
}

/// `GET /app/me/leadership-handovers`: nhóm đang làm trưởng và người sẽ nhận quyền khi xóa tài khoản
/// (APP-42 BR-07).
@freezed
abstract class LeadershipHandover with _$LeadershipHandover {
  const factory LeadershipHandover({
    required String groupName,

    /// `null`: nhóm chỉ còn mình nên sẽ giải tán.
    String? successorName,
  }) = _LeadershipHandover;

  factory LeadershipHandover.fromJson(Map<String, dynamic> json) =>
      _$LeadershipHandoverFromJson(json);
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

/// `POST /app/me/identities/google` (APP-42 AC-02).
@freezed
abstract class LinkGoogleRequest with _$LinkGoogleRequest {
  const factory LinkGoogleRequest({required String idToken, required LoginDevice device}) =
      _LinkGoogleRequest;

  factory LinkGoogleRequest.fromJson(Map<String, dynamic> json) =>
      _$LinkGoogleRequestFromJson(json);
}

/// Thao tác chỉ gửi thông tin thiết bị (gửi mã xóa tài khoản, BR-10 của APP-42).
@freezed
abstract class DeviceOnlyRequest with _$DeviceOnlyRequest {
  const factory DeviceOnlyRequest({required LoginDevice device}) = _DeviceOnlyRequest;

  factory DeviceOnlyRequest.fromJson(Map<String, dynamic> json) =>
      _$DeviceOnlyRequestFromJson(json);
}

/// `POST /app/me/deletion` (APP-42 AC-12): mật khẩu hoặc mã OTP (BR-10). App không lưu.
@freezed
abstract class DeleteAccountRequest with _$DeleteAccountRequest {
  @JsonSerializable(includeIfNull: false)
  const factory DeleteAccountRequest({
    required LoginDevice device,
    String? password,
    String? code,
  }) = _DeleteAccountRequest;

  factory DeleteAccountRequest.fromJson(Map<String, dynamic> json) =>
      _$DeleteAccountRequestFromJson(json);
}

/// Đã gửi mã xóa tài khoản. Thời điểm theo giờ máy chủ.
@freezed
abstract class DeletionOtpSent with _$DeletionOtpSent {
  const factory DeletionOtpSent({
    required DateTime codeSentAt,
    required DateTime codeExpiresAt,
    required DateTime resendAvailableAt,
  }) = _DeletionOtpSent;

  factory DeletionOtpSent.fromJson(Map<String, dynamic> json) => _$DeletionOtpSentFromJson(json);
}

/// `PUT /app/me/device`: mã nhận thông báo đẩy (FID) của máy này (APP-42, APP-06).
@freezed
abstract class RegisterDeviceRequest with _$RegisterDeviceRequest {
  @JsonSerializable(includeIfNull: false)
  const factory RegisterDeviceRequest({
    required String deviceId,
    required ClientPlatform platform,
    required String pushToken,
    String? appVersion,
  }) = _RegisterDeviceRequest;

  factory RegisterDeviceRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterDeviceRequestFromJson(json);
}
