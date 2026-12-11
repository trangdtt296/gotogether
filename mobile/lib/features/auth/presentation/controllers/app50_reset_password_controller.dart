import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:gotogether/features/auth/domain/password_reset_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app50_reset_password_controller.freezed.dart';
part 'app50_reset_password_controller.g.dart';

/// Ô nhập của APP-50, theo thứ tự trên màn hình (để đưa con trỏ tới ô lỗi đầu tiên).
enum ResetField { password, confirm }

@freezed
abstract class App50State with _$App50State {
  const factory App50State({
    /// Dòng báo lỗi dưới ô Mật khẩu mới (MSG-50-01, 02, 04).
    String? passwordError,

    /// Dòng báo lỗi dưới ô Xác nhận mật khẩu mới (MSG-50-01, 07).
    String? confirmError,

    /// Điều kiện mật khẩu đang đạt (BR-01, AC-01).
    @Default(PasswordRules()) PasswordRules rules,

    /// Đang gửi "Lưu mật khẩu" (BR-08).
    @Default(false) bool isSubmitting,

    /// Banner đầu màn hình (E6): mất mạng (MSG-50-08 dùng MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
    ErrorBanner? banner,
  }) = _App50State;
}

/// Việc màn hình phải làm sau khi bấm "Lưu mật khẩu".
sealed class ResetEffect {
  const ResetEffect();
}

/// Không cần làm gì thêm (đã chặn lặp, hoặc lỗi đã hiện ở banner).
class ResetNoEffect extends ResetEffect {
  const ResetNoEffect();
}

/// Có ô báo lỗi: đưa con trỏ vào ô lỗi đầu tiên. [clearFields]: xóa 2 ô (E4).
class ResetFieldError extends ResetEffect {
  const ResetFieldError(this.field, {this.clearFields = false});

  final ResetField field;
  final bool clearFields;
}

/// Lưu thành công (luồng chính bước 7). [passwordCreated]: tạo mật khẩu lần đầu (A2), máy chủ không
/// đăng xuất thiết bị nào.
class ResetDone extends ResetEffect {
  const ResetDone({required this.passwordCreated});

  final bool passwordCreated;
}

/// Popup MSG-50-05 (E5): phiên đặt lại hết hạn hoặc đã dùng.
class ResetSessionExpired extends ResetEffect {
  const ResetSessionExpired();
}

/// Popup MSG-01-05: tài khoản vừa bị khóa do vi phạm.
class ResetAccountLocked extends ResetEffect {
  const ResetAccountLocked();
}

/// Điều phối APP-50: kiểm tra trên máy (V-01 tới V-03), gọi API đặt mật khẩu mới, đổi mã lỗi thành
/// state và [ResetEffect]. Mật khẩu không nằm trong state.
@riverpod
class App50ResetPasswordController extends _$App50ResetPasswordController {
  @override
  App50State build() => const App50State();

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// AC-01: gõ vào ô Mật khẩu mới thì cập nhật danh sách điều kiện, ẩn dòng báo lỗi.
  void onPasswordChanged(String password) {
    state = state.copyWith(rules: PasswordRules.of(password), passwordError: null);
  }

  /// Gõ vào ô Xác nhận mật khẩu mới thì ẩn dòng báo lỗi của ô đó.
  void onConfirmChanged() {
    if (state.confirmError != null) state = state.copyWith(confirmError: null);
  }

  /// AC-03: bấm "Lưu mật khẩu" (hoặc phím "Xong" ở ô cuối).
  Future<ResetEffect> submit({
    required String resetToken,
    required String password,
    required String confirm,
  }) async {
    if (state.isSubmitting) return const ResetNoEffect(); // BR-08

    // V-01 tới V-03, E1 tới E3: kiểm tra trên máy, không gửi máy chủ khi còn lỗi
    final passwordError = password.isEmpty
        ? _missing('mật khẩu mới')
        : (PasswordRules.of(password).isValid ? null : msgBody(MsgCode.MSG_50_02));
    final confirmError = confirm.isEmpty
        ? _missing('xác nhận mật khẩu mới')
        : (confirm == password ? null : msgBody(MsgCode.MSG_50_07));
    if (passwordError != null || confirmError != null) {
      state = state.copyWith(passwordError: passwordError, confirmError: confirmError);
      _track('validation_error');
      return ResetFieldError(passwordError != null ? ResetField.password : ResetField.confirm);
    }

    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final request = ResetPasswordRequest(
        resetToken: resetToken,
        password: password,
        device: await ref.read(loginDeviceProvider.future),
      );
      final res = await guardApi(() => ref.read(authApiProvider).resetPassword(request));
      _track('success', hadPassword: !res.passwordCreated);
      return ResetDone(passwordCreated: res.passwordCreated);
    } on AppFailure catch (f) {
      return _handleFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  ResetEffect _handleFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E6, V-06: banner, giữ nguyên nội dung đã nhập
      state = state.copyWith(banner: ErrorBanner.network);
      _track('error');
      return const ResetNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_50_04:
        // E4: trùng mật khẩu hiện tại → báo dưới ô Mật khẩu mới, xóa 2 ô
        state = state.copyWith(
          passwordError: f.message,
          confirmError: null,
          rules: const PasswordRules(),
        );
        _track('same_as_old');
        return const ResetFieldError(ResetField.password, clearFields: true);
      case MsgCode.MSG_50_01:
      case MsgCode.MSG_50_02:
        state = state.copyWith(passwordError: f.message);
        _track('validation_error');
        return const ResetFieldError(ResetField.password);
      case MsgCode.MSG_50_05:
        _track('expired');
        return const ResetSessionExpired();
      case MsgCode.MSG_01_05:
        _track('error');
        return const ResetAccountLocked();
    }
    // E6: máy chủ lỗi → banner MSG-47-08 (4xx không có MSG: toast nội dung máy chủ trả)
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    _track('error');
    return const ResetNoEffect();
  }

  /// A1: người dùng chọn "Hủy" ở MSG-50-06 thì hủy phiên đặt lại. Không chờ kết quả: phiên vẫn tự
  /// hết hạn sau 10 phút nếu việc hủy không tới được máy chủ.
  void cancelSession(String resetToken) {
    _analytics.track('reset_password_cancel');
    unawaited(
      guardApi(
        () => ref
            .read(authApiProvider)
            .cancelResetPassword(CancelResetPasswordRequest(resetToken: resetToken)),
      ).then((_) {}, onError: (_) {}),
    );
  }

  /// MSG-50-01 với chỗ trống là tên ô.
  static String _missing(String field) =>
      msgBody(MsgCode.MSG_50_01, {'mật khẩu mới / xác nhận mật khẩu mới': field});

  /// Sự kiện `reset_password_submit` (mục 12).
  void _track(String result, {bool? hadPassword}) =>
      _analytics.track('reset_password_submit', {'result': result, 'hadPassword': ?hadPassword});
}
