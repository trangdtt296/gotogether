import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'account_models.freezed.dart';
part 'account_models.g.dart';

/// `GET /app/me/account`: mục "Tài khoản" của APP-42 (STT 2, STT 9).
@freezed
abstract class AccountSummary with _$AccountSummary {
  const factory AccountSummary({
    /// BR-09: có mật khẩu thì "Đổi mật khẩu", chưa có thì "Tạo mật khẩu".
    required bool hasPassword,
    String? username,
    String? email,
  }) = _AccountSummary;

  factory AccountSummary.fromJson(Map<String, dynamic> json) => _$AccountSummaryFromJson(json);
}

/// `POST /app/me/password` (APP-51 AC-04). Xác nhận mật khẩu (V-04) chỉ kiểm tra ở app.
@freezed
abstract class ChangePasswordRequest with _$ChangePasswordRequest {
  const factory ChangePasswordRequest({
    /// Chỉ gửi qua HTTPS, app không lưu.
    required String currentPassword,
    required String newPassword,
    required LoginDevice device,
  }) = _ChangePasswordRequest;

  factory ChangePasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestFromJson(json);
}
