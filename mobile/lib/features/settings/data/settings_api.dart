import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_api.g.dart';

/// API của màn Cài đặt và Đổi mật khẩu (contracts/openapi, tag "App – Cài đặt",
/// "App – Đổi mật khẩu").
@RestApi()
abstract class SettingsApi {
  factory SettingsApi(Dio dio, {String? baseUrl}) = _SettingsApi;

  /// Tên đăng nhập, email, đã có mật khẩu chưa (APP-42 STT 2, BR-09).
  @GET('/app/me/account')
  Future<AccountSummary> account();

  /// 4 công tắc thông báo (APP-42 BR-01).
  @GET('/app/me/notification-settings')
  Future<NotificationSettings> notificationSettings();

  /// Lưu ngay khi gạt công tắc, gửi đủ 4 công tắc (APP-42 AC-01).
  @PUT('/app/me/notification-settings')
  Future<NotificationSettings> updateNotificationSettings(@Body() NotificationSettings body);

  /// Đăng ký mã nhận thông báo đẩy của máy này (APP-06, APP-42).
  @PUT('/app/me/device')
  Future<void> registerDevice(@Body() RegisterDeviceRequest body);

  /// Gỡ mã nhận thông báo đẩy của máy này, vd khi đăng xuất (APP-42 A2).
  @DELETE('/app/me/device/{deviceId}')
  Future<void> unregisterDevice(@Path('deviceId') String deviceId);

  /// Hủy phiên của thiết bị hiện tại ở máy chủ (APP-42 A2).
  @POST('/app/auth/logout')
  Future<void> logout();

  /// Liên kết Google (APP-42 AC-02, BR-02).
  @POST('/app/me/identities/google')
  Future<void> linkGoogle(@Body() LinkGoogleRequest body);

  /// Hủy liên kết Google (APP-42 AC-05).
  @DELETE('/app/me/identities/google')
  Future<void> unlinkGoogle();

  /// Ai nhận quyền trưởng nhóm nếu xóa tài khoản (APP-42 BR-07).
  @GET('/app/me/leadership-handovers')
  Future<List<LeadershipHandover>> leadershipHandovers();

  /// Gửi mã xác thực lại cho tài khoản chưa có mật khẩu (APP-42 BR-10).
  @POST('/app/me/deletion/otp')
  Future<DeletionOtpSent> sendDeletionOtp(@Body() DeviceOnlyRequest body);

  /// Xác nhận xóa tài khoản: chờ xóa 30 ngày, mọi phiên bị hủy (APP-42 AC-12).
  @POST('/app/me/deletion')
  Future<void> deleteAccount(@Body() DeleteAccountRequest body);

  /// Đổi mật khẩu, nhận phiên mới cho thiết bị hiện tại (APP-51 AC-04, BR-05).
  @POST('/app/me/password')
  Future<SessionTokens> changePassword(@Body() ChangePasswordRequest body);
}

@riverpod
SettingsApi settingsApi(Ref ref) => SettingsApi(ref.watch(dioProvider));

/// Thông tin tài khoản cho APP-42. Làm mới sau khi đổi mật khẩu.
@riverpod
Future<AccountSummary> accountSummary(Ref ref) {
  final api = ref.watch(settingsApiProvider);
  return guardApi(api.account);
}
