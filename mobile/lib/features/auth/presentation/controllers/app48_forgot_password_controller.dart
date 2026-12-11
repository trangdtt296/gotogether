import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/email_format.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/domain/password_reset_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app48_forgot_password_controller.freezed.dart';
part 'app48_forgot_password_controller.g.dart';

@freezed
abstract class App48State with _$App48State {
  const factory App48State({
    /// Dòng báo lỗi dưới ô Email (MSG-48-01 tới MSG-48-04).
    String? emailError,

    /// Đang gửi yêu cầu (BR-07).
    @Default(false) bool isSubmitting,

    /// Banner đầu màn hình (E7): mất mạng (MSG-48-08 dùng MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
    ErrorBanner? banner,
  }) = _App48State;
}

/// Việc màn hình phải làm sau khi bấm "Gửi mã xác nhận".
sealed class ForgotEffect {
  const ForgotEffect();
}

/// Không cần làm gì thêm (lỗi đã hiện trong state).
class ForgotNoEffect extends ForgotEffect {
  const ForgotNoEffect();
}

/// Gửi mã thành công: chuyển APP-04 luồng 2 (luồng chính bước 5).
class ForgotGoToOtp extends ForgotEffect {
  const ForgotGoToOtp(this.sent);

  final OtpSent sent;
}

/// Popup MSG-01-05 (E5) hoặc MSG-48-07 (E6).
class ForgotShowDialog extends ForgotEffect {
  const ForgotShowDialog(this.msgCode);

  final String msgCode;
}

/// Điều phối APP-48: kiểm tra trên máy (V-01, V-02), gọi API gửi mã, đổi mã lỗi thành state và
/// [ForgotEffect].
@riverpod
class App48ForgotPasswordController extends _$App48ForgotPasswordController {
  @override
  App48State build() => const App48State();

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// Sự kiện `forgot_view` (mục 12).
  void trackView(ForgotPasswordSource source) =>
      _analytics.track('forgot_view', {'source': source.analyticsValue});

  /// AC-01: gõ vào ô Email thì ẩn dòng báo lỗi.
  void clearEmailError() {
    if (state.emailError != null) state = state.copyWith(emailError: null);
  }

  /// AC-02: bấm "Gửi mã xác nhận".
  Future<ForgotEffect> submit(String rawEmail) async {
    if (state.isSubmitting) return const ForgotNoEffect(); // BR-07
    // BR-01: bỏ khoảng trắng đầu, cuối, không phân biệt hoa thường
    final email = normalizeEmailInput(rawEmail);
    // V-01, E1 / V-02, E2: không gửi máy chủ
    final emailError = email.isEmpty
        ? msgBody(MsgCode.MSG_48_01)
        : (isValidEmail(email) ? null : msgBody(MsgCode.MSG_48_02));
    if (emailError != null) {
      state = state.copyWith(emailError: emailError);
      return const ForgotNoEffect();
    }

    state = state.copyWith(isSubmitting: true, emailError: null, banner: null);
    try {
      final request = ForgotPasswordRequest(
        email: email,
        device: await ref.read(loginDeviceProvider.future),
      );
      final sent = await guardApi(() => ref.read(authApiProvider).forgotPassword(request));
      _track('success');
      return ForgotGoToOtp(sent);
    } on AppFailure catch (f) {
      return _handleFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  ForgotEffect _handleFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E7, V-06: banner, giữ nguyên email đã nhập
      state = state.copyWith(banner: ErrorBanner.network);
      _track('error');
      return const ForgotNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_48_01:
      case MsgCode.MSG_48_02:
        state = state.copyWith(emailError: f.message);
        _track('error');
        return const ForgotNoEffect();
      case MsgCode.MSG_48_03:
        // E3, BR-02
        state = state.copyWith(emailError: f.message);
        _track('not_registered');
        return const ForgotNoEffect();
      case MsgCode.MSG_48_04:
        // E4: kèm số phút phải chờ
        state = state.copyWith(emailError: f.message);
        _track('rate_limited');
        return const ForgotNoEffect();
      case MsgCode.MSG_01_05:
        _track('locked');
        return const ForgotShowDialog(MsgCode.MSG_01_05);
      case MsgCode.MSG_48_07:
        _track('error');
        return const ForgotShowDialog(MsgCode.MSG_48_07);
    }
    // E7: máy chủ lỗi → banner MSG-47-08 (4xx không có MSG: toast nội dung máy chủ trả)
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    _track('error');
    return const ForgotNoEffect();
  }

  /// Sự kiện `forgot_submit` (mục 12).
  void _track(String result) => _analytics.track('forgot_submit', {'result': result});
}
