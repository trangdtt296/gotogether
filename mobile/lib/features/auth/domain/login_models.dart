import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_models.freezed.dart';
part 'login_models.g.dart';

/// Thiết bị đăng nhập (phiên theo thiết bị, ngưỡng thất bại theo thiết bị – APP-03 BR-13).
@freezed
abstract class LoginDevice with _$LoginDevice {
  const factory LoginDevice({
    required String deviceId,
    required String deviceName,

    /// IOS | ANDROID
    required String platform,
  }) = _LoginDevice;

  factory LoginDevice.fromJson(Map<String, dynamic> json) => _$LoginDeviceFromJson(json);
}

/// `POST /auth/login` (APP-03 AC-04, AC-13).
@freezed
abstract class PasswordLoginRequest with _$PasswordLoginRequest {
  const factory PasswordLoginRequest({
    required String identifier,
    required String password,
    required LoginDevice device,
    @Default(false) bool restoreAccount,
    String? attestationToken,
  }) = _PasswordLoginRequest;

  factory PasswordLoginRequest.fromJson(Map<String, dynamic> json) =>
      _$PasswordLoginRequestFromJson(json);
}

/// `POST /auth/login/social` (APP-03 A1, A9, A10).
@freezed
abstract class SocialLoginRequest with _$SocialLoginRequest {
  const factory SocialLoginRequest({
    /// GOOGLE | APPLE
    required String provider,
    required String idToken,
    required LoginDevice device,
    List<int>? consentDocumentIds,
    @Default(false) bool restoreAccount,
    String? attestationToken,
  }) = _SocialLoginRequest;

  factory SocialLoginRequest.fromJson(Map<String, dynamic> json) =>
      _$SocialLoginRequestFromJson(json);
}

@freezed
abstract class SessionTokens with _$SessionTokens {
  const factory SessionTokens({required String accessToken, required String refreshToken}) =
      _SessionTokens;

  factory SessionTokens.fromJson(Map<String, dynamic> json) => _$SessionTokensFromJson(json);
}

/// Văn bản cần tích đồng ý ở bảng MSG-03-13 (BR-10).
@freezed
abstract class ConsentDocument with _$ConsentDocument {
  const factory ConsentDocument({
    required int id,

    /// TERMS_PRIVACY | SENSITIVE_DATA
    required String type,
    required int versionNo,
    required DateTime effectiveAt,
  }) = _ConsentDocument;

  factory ConsentDocument.fromJson(Map<String, dynamic> json) => _$ConsentDocumentFromJson(json);
}

/// Kết quả đăng nhập: SUCCESS, PENDING_DELETION (A8), CONSENT_REQUIRED (A10).
@freezed
abstract class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    required String result,
    SessionTokens? tokens,
    @Default(false) bool profileCompleted,
    @Default(false) bool newAccount,
    @Default(false) bool restored,
    DateTime? purgeAfter,
    @Default(<ConsentDocument>[]) List<ConsentDocument> consentDocuments,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);

  static const success = 'SUCCESS';
  static const pendingDeletion = 'PENDING_DELETION';
  static const consentRequired = 'CONSENT_REQUIRED';
}
