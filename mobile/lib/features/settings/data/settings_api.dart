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

  /// Đổi mật khẩu, nhận phiên mới cho thiết bị hiện tại (APP-51 AC-04, BR-05).
  @POST('/app/me/password')
  Future<SessionTokens> changePassword(@Body() ChangePasswordRequest body);
}

@riverpod
SettingsApi settingsApi(Ref ref) => SettingsApi(ref.watch(dioProvider));

/// Thông tin tài khoản cho APP-42. Làm mới sau khi tạo mật khẩu (A9 của APP-42).
@riverpod
Future<AccountSummary> accountSummary(Ref ref) {
  final api = ref.watch(settingsApiProvider);
  return guardApi(api.account);
}
