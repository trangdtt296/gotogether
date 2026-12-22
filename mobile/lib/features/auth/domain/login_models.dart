import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/features/auth/domain/social_provider.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';

part 'login_models.freezed.dart';
part 'login_models.g.dart';

/// Thiết bị đăng nhập (phiên theo thiết bị, ngưỡng thất bại theo thiết bị – APP-03 BR-13).
@freezed
abstract class LoginDevice with _$LoginDevice {
  const factory LoginDevice({
    required String deviceId,
    required String deviceName,
    required ClientPlatform platform,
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
    required SocialProvider provider,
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
    required LegalDocumentType type,
    required int versionNo,
    required DateTime effectiveAt,
  }) = _ConsentDocument;

  factory ConsentDocument.fromJson(Map<String, dynamic> json) => _$ConsentDocumentFromJson(json);
}

/// Kết quả đăng nhập không phải lỗi (APP-03).
enum LoginResult {
  /// Đăng nhập xong, có `tokens`.
  @JsonValue('SUCCESS')
  success,

  /// A8: tài khoản đang chờ xóa, hỏi khôi phục (MSG-03-12).
  @JsonValue('PENDING_DELETION')
  pendingDeletion,

  /// A10: tài khoản mới qua Google / Apple, cần đồng ý điều khoản (MSG-03-13).
  @JsonValue('CONSENT_REQUIRED')
  consentRequired,
}

/// Kết quả đăng nhập: [LoginResult] kèm phiên hoặc dữ liệu cho bước tiếp theo.
@freezed
abstract class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    required LoginResult result,
    SessionTokens? tokens,
    @Default(false) bool profileCompleted,
    @Default(false) bool newAccount,
    @Default(false) bool restored,
    DateTime? purgeAfter,
    @Default(<ConsentDocument>[]) List<ConsentDocument> consentDocuments,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
}
