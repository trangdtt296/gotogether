import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'otp_models.freezed.dart';
part 'otp_models.g.dart';

/// Luồng của APP-04 (BR-01): 1 – xác thực email đăng ký (APP-49), 2 – đặt lại mật khẩu (APP-48).
enum OtpFlow {
  @JsonValue('REGISTER')
  register('register'),
  @JsonValue('RESET_PASSWORD')
  resetPassword('reset');

  OtpFlow(this.analyticsValue);

  /// Giá trị "mục đích" của sự kiện đo lường (mục 13).
  final String analyticsValue;
}

/// `POST /auth/otp/verify` (APP-04 AC-01, AC-03).
@freezed
abstract class VerifyOtpRequest with _$VerifyOtpRequest {
  const factory VerifyOtpRequest({
    required String email,
    required OtpFlow flow,
    required String code,
  }) = _VerifyOtpRequest;

  factory VerifyOtpRequest.fromJson(Map<String, dynamic> json) => _$VerifyOtpRequestFromJson(json);
}

/// Mã đúng: phiên dùng 1 lần cho APP-52 (BR-12) / APP-50 (BR-07). Chỉ giữ trong bộ nhớ.
@freezed
abstract class VerifyOtpResponse with _$VerifyOtpResponse {
  const factory VerifyOtpResponse({
    required OtpFlow flow,
    required String verificationToken,
    required DateTime expiresAt,
  }) = _VerifyOtpResponse;

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpResponseFromJson(json);
}

/// `POST /auth/otp/resend` (APP-04 AC-04).
@freezed
abstract class ResendOtpRequest with _$ResendOtpRequest {
  const factory ResendOtpRequest({
    required String email,
    required OtpFlow flow,
    required LoginDevice device,
  }) = _ResendOtpRequest;

  factory ResendOtpRequest.fromJson(Map<String, dynamic> json) => _$ResendOtpRequestFromJson(json);
}

/// Đã gửi mã (APP-49, APP-48, "Gửi lại mã" ở APP-04). Thời điểm theo giờ máy chủ.
@freezed
abstract class OtpSent with _$OtpSent {
  const factory OtpSent({
    required String email,
    required DateTime codeSentAt,
    required DateTime codeExpiresAt,
    required DateTime resendAvailableAt,
  }) = _OtpSent;

  factory OtpSent.fromJson(Map<String, dynamic> json) => _$OtpSentFromJson(json);
}
