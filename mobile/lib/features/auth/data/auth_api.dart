import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_api.g.dart';

/// API đăng nhập, đăng ký (contracts/openapi, tag "App – Đăng nhập", "App – Đăng ký").
@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  /// Đăng nhập bằng tên đăng nhập / email và mật khẩu (APP-03 AC-04, AC-13).
  @POST('/auth/login')
  Future<LoginResponse> login(@Body() PasswordLoginRequest body);

  /// Đăng nhập / đăng ký nhanh bằng Google hoặc Apple (APP-03 A1, A9, A10).
  @POST('/auth/login/social')
  Future<LoginResponse> socialLogin(@Body() SocialLoginRequest body);

  /// Đăng ký bước 1: gửi mã xác nhận email (APP-49 AC-06).
  @POST('/auth/register/email')
  Future<RegisterEmailResponse> registerSendEmailCode(@Body() RegisterEmailRequest body);
}

@riverpod
AuthApi authApi(Ref ref) => AuthApi(ref.watch(dioProvider));
