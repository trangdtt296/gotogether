import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/domain/password_reset_models.dart';
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_api.g.dart';

/// API đăng nhập, đăng ký, mã OTP, quên mật khẩu (contracts/openapi, tag "App – Đăng nhập",
/// "App – Đăng ký", "App – Mã OTP", "App – Quên mật khẩu").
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
  Future<OtpSent> registerSendEmailCode(@Body() RegisterEmailRequest body);

  /// Đăng ký bước 2: hoàn tất, tạo tài khoản và đăng nhập (APP-52 AC-05).
  @POST('/auth/register/complete')
  Future<LoginResponse> completeRegister(@Body() CompleteRegisterRequest body);

  /// Hủy phiên đăng ký khi thoát ở APP-52 (A2).
  @POST('/auth/register/cancel')
  Future<void> cancelRegister(@Body() CancelRegisterRequest body);

  /// Quên mật khẩu: gửi mã đặt lại mật khẩu (APP-48 AC-02).
  @POST('/auth/password/forgot')
  Future<OtpSent> forgotPassword(@Body() ForgotPasswordRequest body);

  /// Đặt mật khẩu mới bằng phiên đặt lại (APP-50 AC-03).
  @POST('/auth/password/reset')
  Future<ResetPasswordResponse> resetPassword(@Body() ResetPasswordRequest body);

  /// Hủy phiên đặt lại mật khẩu (APP-50 A1).
  @POST('/auth/password/reset/cancel')
  Future<void> cancelResetPassword(@Body() CancelResetPasswordRequest body);

  /// Kiểm tra mã OTP, nhận phiên đăng ký / đặt lại mật khẩu (APP-04 AC-01, AC-03).
  @POST('/auth/otp/verify')
  Future<VerifyOtpResponse> verifyOtp(@Body() VerifyOtpRequest body);

  /// Gửi lại mã tới cùng email, cùng mục đích (APP-04 AC-04).
  @POST('/auth/otp/resend')
  Future<OtpSent> resendOtp(@Body() ResendOtpRequest body);
}

@riverpod
AuthApi authApi(Ref ref) => AuthApi(ref.watch(dioProvider));
