import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'password_reset_models.freezed.dart';
part 'password_reset_models.g.dart';

/// `POST /auth/password/forgot` (APP-48 AC-02).
@freezed
abstract class ForgotPasswordRequest with _$ForgotPasswordRequest {
  const factory ForgotPasswordRequest({required String email, required LoginDevice device}) =
      _ForgotPasswordRequest;

  factory ForgotPasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$ForgotPasswordRequestFromJson(json);
}

/// `POST /auth/password/reset` (APP-50 AC-03). Xác nhận mật khẩu (V-03) chỉ kiểm tra ở app.
@freezed
abstract class ResetPasswordRequest with _$ResetPasswordRequest {
  const factory ResetPasswordRequest({
    /// Mã phiên đặt lại nhận ở APP-04 luồng 2 (BR-04), chỉ giữ trong bộ nhớ.
    required String resetToken,

    /// Chỉ gửi qua HTTPS, app không lưu (mục 11).
    required String password,
    required LoginDevice device,
  }) = _ResetPasswordRequest;

  factory ResetPasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$ResetPasswordRequestFromJson(json);
}

/// Đã lưu mật khẩu mới. [passwordCreated]: tài khoản Google / Apple vừa tạo mật khẩu lần đầu (A2),
/// máy chủ không đăng xuất thiết bị nào.
@freezed
abstract class ResetPasswordResponse with _$ResetPasswordResponse {
  const factory ResetPasswordResponse({required bool passwordCreated}) = _ResetPasswordResponse;

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) =>
      _$ResetPasswordResponseFromJson(json);
}

/// `POST /auth/password/reset/cancel` (APP-50 A1): hủy phiên đặt lại khi chọn "Hủy" ở MSG-50-06.
@freezed
abstract class CancelResetPasswordRequest with _$CancelResetPasswordRequest {
  const factory CancelResetPasswordRequest({required String resetToken}) =
      _CancelResetPasswordRequest;

  factory CancelResetPasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$CancelResetPasswordRequestFromJson(json);
}
