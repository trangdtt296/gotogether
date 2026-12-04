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

/// `POST /auth/register/username/check` (APP-52 AC-02): báo sớm tên đăng nhập còn trống (BR-06).
@freezed
abstract class CheckUsernameRequest with _$CheckUsernameRequest {
  const factory CheckUsernameRequest({required String username, required LoginDevice device}) =
      _CheckUsernameRequest;

  factory CheckUsernameRequest.fromJson(Map<String, dynamic> json) =>
      _$CheckUsernameRequestFromJson(json);
}

/// Tên còn trống. Tên trùng / dành riêng trả lỗi MSG-52-03 / MSG-52-04.
@freezed
abstract class CheckUsernameResponse with _$CheckUsernameResponse {
  const factory CheckUsernameResponse({required String username, required bool available}) =
      _CheckUsernameResponse;

  factory CheckUsernameResponse.fromJson(Map<String, dynamic> json) =>
      _$CheckUsernameResponseFromJson(json);
}

/// `POST /auth/register/complete` (APP-52 AC-05). Xác nhận mật khẩu (V-05) chỉ kiểm tra ở app.
@freezed
abstract class CompleteRegisterRequest with _$CompleteRegisterRequest {
  const factory CompleteRegisterRequest({
    /// Mã phiên đăng ký nhận ở APP-04 (BR-12), chỉ giữ trong bộ nhớ.
    required String verificationToken,
    required String username,

    /// BR-08: chỉ gửi qua HTTPS, app không lưu.
    required String password,
    required LoginDevice device,
  }) = _CompleteRegisterRequest;

  factory CompleteRegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$CompleteRegisterRequestFromJson(json);
}

/// `POST /auth/register/cancel` (APP-52 A2): hủy phiên đăng ký khi người dùng chọn "Thoát".
@freezed
abstract class CancelRegisterRequest with _$CancelRegisterRequest {
  const factory CancelRegisterRequest({required String verificationToken}) = _CancelRegisterRequest;

  factory CancelRegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$CancelRegisterRequestFromJson(json);
}
