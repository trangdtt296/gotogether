import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'register_models.freezed.dart';
part 'register_models.g.dart';

/// `POST /auth/register/email` (APP-49 AC-06).
@freezed
abstract class RegisterEmailRequest with _$RegisterEmailRequest {
  const factory RegisterEmailRequest({
    required String email,

    /// BR-09: ô 1 "Điều khoản sử dụng và Chính sách quyền riêng tư".
    required bool acceptTerms,

    /// BR-09: ô 2 "Chính sách dữ liệu nhạy cảm".
    required bool acceptSensitiveData,
    required LoginDevice device,
  }) = _RegisterEmailRequest;

  factory RegisterEmailRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterEmailRequestFromJson(json);
}

/// Đã gửi mã: dữ liệu mang sang APP-04 luồng 1.
@freezed
abstract class RegisterEmailResponse with _$RegisterEmailResponse {
  const factory RegisterEmailResponse({
    required String email,
    required DateTime codeExpiresAt,
    required DateTime resendAvailableAt,
  }) = _RegisterEmailResponse;

  factory RegisterEmailResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterEmailResponseFromJson(json);
}
