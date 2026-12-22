import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app51_change_password_controller.freezed.dart';
part 'app51_change_password_controller.g.dart';

/// Ô nhập của APP-51, theo thứ tự trên màn hình (để đưa con trỏ tới ô lỗi đầu tiên).
enum ChangePasswordField { current, password, confirm }

@freezed
abstract class App51State with _$App51State {
  const factory App51State({
    /// Dòng báo lỗi dưới ô Mật khẩu hiện tại (MSG-51-01, 03).
    String? currentError,

    /// Dòng báo lỗi dưới ô Mật khẩu mới (MSG-51-01, 02, 05).
    String? passwordError,

    /// Dòng báo lỗi dưới ô Xác nhận mật khẩu mới (MSG-51-01, 07).
    String? confirmError,

    /// Điều kiện mật khẩu mới đang đạt (BR-02, AC-01).
    @Default(PasswordRules()) PasswordRules rules,

    /// Điều kiện "Khác mật khẩu hiện tại" (BR-03, luồng chính bước 3).
    @Default(false) bool differentFromCurrent,

    /// Đang gửi "Cập nhật mật khẩu" (BR-07).
    @Default(false) bool isSubmitting,

    /// Banner đầu màn hình (E4): mất mạng (MSG-51-09 dùng MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
    ErrorBanner? banner,
  }) = _App51State;
}

/// Việc màn hình phải làm sau khi bấm "Cập nhật mật khẩu".
sealed class ChangePasswordEffect {
  const ChangePasswordEffect();
}

class ChangePasswordNoEffect extends ChangePasswordEffect {
  const ChangePasswordNoEffect();
}

/// Có ô báo lỗi: đưa con trỏ vào ô lỗi đầu tiên.
class ChangePasswordFieldError extends ChangePasswordEffect {
  const ChangePasswordFieldError(this.field);

  final ChangePasswordField field;
}

/// Đổi thành công (luồng chính bước 8): về APP-42 kèm toast MSG-51-06.
class ChangePasswordDone extends ChangePasswordEffect {
  const ChangePasswordDone();
}

/// Popup MSG-51-04 (E3): tài khoản đang khóa tạm.
class ChangePasswordLocked extends ChangePasswordEffect {
  const ChangePasswordLocked(this.params);

  final Map<String, dynamic> params;
}

/// Điều phối APP-51: kiểm tra trên máy (V-01 tới V-04), gọi API đổi mật khẩu, lưu phiên mới, đổi mã
/// lỗi thành state và [ChangePasswordEffect]. Mật khẩu không nằm trong state.
@riverpod
class App51ChangePasswordController extends _$App51ChangePasswordController {
  @override
  App51State build() => const App51State();

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// Sự kiện `change_password_view` (mục 12).
  void trackView() => _analytics.track('change_password_view');

  /// AC-01: gõ vào ô Mật khẩu hiện tại.
  void onCurrentChanged(String current, String password) {
    state = state.copyWith(currentError: null, differentFromCurrent: _different(password, current));
  }

  /// AC-01: gõ vào ô Mật khẩu mới thì cập nhật danh sách điều kiện, ẩn dòng báo lỗi.
  void onPasswordChanged(String password, String current) {
    state = state.copyWith(
      rules: PasswordRules.of(password),
      differentFromCurrent: _different(password, current),
      passwordError: null,
    );
  }

  /// AC-01: gõ vào ô Xác nhận mật khẩu mới.
  void onConfirmChanged() {
    if (state.confirmError != null) state = state.copyWith(confirmError: null);
  }

  static bool _different(String password, String current) =>
      password.isNotEmpty && password != current;

  /// AC-04: bấm "Cập nhật mật khẩu".
  Future<ChangePasswordEffect> submit({
    required String current,
    required String password,
    required String confirm,
  }) async {
    if (state.isSubmitting) return const ChangePasswordNoEffect(); // BR-07

    // V-01 tới V-04, E1: kiểm tra trên máy, không gửi máy chủ khi còn lỗi
    final currentError = current.isEmpty ? _missing('mật khẩu hiện tại') : null;
    final passwordError = password.isEmpty
        ? _missing('mật khẩu mới')
        : !PasswordRules.of(password).isValid
        ? msgBody(MsgCode.MSG_51_02)
        : password == current
        ? msgBody(MsgCode.MSG_51_05) // V-03, BR-03
        : null;
    final confirmError = confirm.isEmpty
        ? _missing('xác nhận mật khẩu mới')
        : (confirm == password ? null : msgBody(MsgCode.MSG_51_07));
    final first = currentError != null
        ? ChangePasswordField.current
        : passwordError != null
        ? ChangePasswordField.password
        : confirmError != null
        ? ChangePasswordField.confirm
        : null;
    if (first != null) {
      state = state.copyWith(
        currentError: currentError,
        passwordError: passwordError,
        confirmError: confirmError,
      );
      _track(passwordError == msgBody(MsgCode.MSG_51_05) ? 'same_as_old' : 'validation_error');
      return ChangePasswordFieldError(first);
    }

    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final request = ChangePasswordRequest(
        currentPassword: current,
        newPassword: password,
        device: await ref.read(loginDeviceProvider.future),
      );
      final api = ref.read(settingsApiProvider);
      final tokens = await guardApi(() => api.changePassword(request));
      // BR-05: lưu phiên mới của thiết bị hiện tại
      await ref
          .read(sessionRepositoryProvider)
          .start(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
      _track('success');
      return const ChangePasswordDone();
    } on AppFailure catch (f) {
      return _handleFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  ChangePasswordEffect _handleFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E4, V-08: banner, giữ nguyên nội dung đã nhập
      state = state.copyWith(banner: ErrorBanner.network);
      _track('error');
      return const ChangePasswordNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_51_03:
        // E2: báo dưới ô Mật khẩu hiện tại kèm số lần thử còn lại, giữ nguyên nội dung các ô
        state = state.copyWith(currentError: f.message);
        _track('wrong_current');
        return const ChangePasswordFieldError(ChangePasswordField.current);
      case MsgCode.MSG_51_04:
        // E3: popup, không đăng xuất
        _track('locked');
        return ChangePasswordLocked(f.params);
      case MsgCode.MSG_51_05:
        state = state.copyWith(passwordError: f.message);
        _track('same_as_old');
        return const ChangePasswordFieldError(ChangePasswordField.password);
      case MsgCode.MSG_51_01:
      case MsgCode.MSG_51_02:
        state = state.copyWith(passwordError: f.message);
        _track('validation_error');
        return const ChangePasswordFieldError(ChangePasswordField.password);
    }
    // E4: máy chủ lỗi → banner MSG-47-08 (4xx không có MSG: toast nội dung máy chủ trả)
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    _track('error');
    return const ChangePasswordNoEffect();
  }

  /// MSG-51-01 với chỗ trống là tên ô.
  static String _missing(String field) => msgBody(MsgCode.MSG_51_01, {
    'mật khẩu hiện tại / mật khẩu mới / xác nhận mật khẩu mới': field,
  });

  /// Sự kiện `change_password_submit` (mục 12).
  void _track(String result) => _analytics.track('change_password_submit', {'result': result});
}
