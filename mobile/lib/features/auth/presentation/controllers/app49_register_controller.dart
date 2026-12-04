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
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app49_register_controller.freezed.dart';
part 'app49_register_controller.g.dart';

@freezed
abstract class App49RegisterState with _$App49RegisterState {
  const factory App49RegisterState({
    /// Ô tích 1, 2 – mặc định chưa chọn (BR-09, QĐ-45).
    @Default(false) bool acceptTerms,
    @Default(false) bool acceptSensitiveData,

    /// Dòng báo lỗi dưới ô Email (MSG-49-01, MSG-49-04).
    String? emailError,

    /// Dòng báo lỗi dưới từng ô tích (MSG-49-12).
    @Default(false) bool termsError,
    @Default(false) bool sensitiveError,

    /// Dòng báo lỗi phía trên nút "Gửi mã xác nhận" (MSG-49-09).
    String? limitError,

    /// Đang gửi yêu cầu (BR-11).
    @Default(false) bool isSubmitting,

    /// Banner đầu màn hình (E10): mất mạng (MSG-49-10 dùng MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
    ErrorBanner? banner,
  }) = _App49RegisterState;
}

/// Việc màn hình phải làm sau khi bấm "Gửi mã xác nhận".
sealed class RegisterEffect {
  const RegisterEffect();
}

/// Không cần làm gì thêm (lỗi đã hiện trong state).
class RegisterNoEffect extends RegisterEffect {
  const RegisterNoEffect();
}

/// Gửi mã thành công: chuyển APP-04 luồng 1 (luồng chính bước 6).
class RegisterGoToOtp extends RegisterEffect {
  const RegisterGoToOtp(this.sent);

  final OtpSent sent;
}

/// Popup MSG-49-06 (E5), MSG-49-11 (E9), MSG-49-13 (E12).
class RegisterShowDialog extends RegisterEffect {
  const RegisterShowDialog(this.msgCode, {required this.email, this.params = const {}});

  final String msgCode;

  /// Email đã nhập, để điền sẵn ở APP-03 / APP-48.
  final String email;
  final Map<String, dynamic> params;
}

/// Điều phối APP-49: kiểm tra trên máy (V-01, V-04, V-12), gọi API gửi mã, đổi mã lỗi thành state
/// và [RegisterEffect].
@riverpod
class App49RegisterController extends _$App49RegisterController {
  @override
  App49RegisterState build() => const App49RegisterState();

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// Sự kiện `register_view` (mục 12): mở lần đầu hoặc quay lại từ APP-04.
  void trackView(RegisterSource source) =>
      _analytics.track('register_view', {'source': source.analyticsValue});

  /// AC-04: bấm ô tích thì đổi trạng thái và ẩn MSG-49-12 của ô đó.
  void toggleTerms() => state = state.copyWith(acceptTerms: !state.acceptTerms, termsError: false);

  void toggleSensitiveData() => state = state.copyWith(
    acceptSensitiveData: !state.acceptSensitiveData,
    sensitiveError: false,
  );

  /// Mục 6 STT 8: người dùng sửa ô Email thì ẩn dòng báo lỗi.
  void clearEmailError() {
    if (state.emailError != null || state.limitError != null) {
      state = state.copyWith(emailError: null, limitError: null);
    }
  }

  /// AC-03: rời ô Email khi ô có nội dung thì kiểm tra định dạng (V-04).
  void validateEmailOnBlur(String raw) {
    final email = normalizeEmailInput(raw);
    if (email.isEmpty) return;
    if (!isValidEmail(email)) {
      state = state.copyWith(emailError: msgBody(MsgCode.MSG_49_04));
    }
  }

  /// AC-06: bấm "Gửi mã xác nhận".
  Future<RegisterEffect> submit(String rawEmail) async {
    if (state.isSubmitting) return const RegisterNoEffect(); // BR-11
    // BR-03: bỏ khoảng trắng đầu, cuối và đổi chữ thường
    final email = normalizeEmailInput(rawEmail);
    // V-01, E1 / V-04, E4
    final emailError = email.isEmpty
        ? msgBody(MsgCode.MSG_49_01)
        : (isValidEmail(email) ? null : msgBody(MsgCode.MSG_49_04));
    // V-12, E11
    final termsError = !state.acceptTerms;
    final sensitiveError = !state.acceptSensitiveData;
    if (emailError != null || termsError || sensitiveError) {
      state = state.copyWith(
        emailError: emailError,
        termsError: termsError,
        sensitiveError: sensitiveError,
        limitError: null,
      );
      _track(emailError != null ? 'validation_error' : 'consent_missing');
      return const RegisterNoEffect();
    }

    state = state.copyWith(isSubmitting: true, banner: null, limitError: null);
    try {
      final request = RegisterEmailRequest(
        email: email,
        acceptTerms: state.acceptTerms,
        acceptSensitiveData: state.acceptSensitiveData,
        device: await ref.read(loginDeviceProvider.future),
      );
      final sent = await guardApi(() => ref.read(authApiProvider).registerSendEmailCode(request));
      _track('success');
      return RegisterGoToOtp(sent);
    } on AppFailure catch (f) {
      return _handleFailure(f, email);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  RegisterEffect _handleFailure(AppFailure f, String email) {
    if (f.kind == FailureKind.network) {
      // E10, V-11: banner, giữ nguyên nội dung đã nhập
      state = state.copyWith(banner: ErrorBanner.network);
      _track('network_error');
      return const RegisterNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_49_01:
      case MsgCode.MSG_49_04:
        state = state.copyWith(emailError: f.message);
        _track('validation_error');
        return const RegisterNoEffect();
      case MsgCode.MSG_49_12:
        // App đã chặn khi chưa tích (V-12), nên máy chủ chỉ trả mã này khi yêu cầu bất thường (vd
        // app và máy chủ lệch tên trường). Đã tích đủ 2 ô thì báo máy chủ lỗi thay vì im lặng.
        if (state.acceptTerms && state.acceptSensitiveData) break;
        state = state.copyWith(
          termsError: !state.acceptTerms,
          sensitiveError: !state.acceptSensitiveData,
        );
        _track('consent_missing');
        return const RegisterNoEffect();
      case MsgCode.MSG_49_09:
        // E8: báo phía trên nút, không chuyển màn hình
        state = state.copyWith(limitError: f.message);
        _track('rate_limited');
        return const RegisterNoEffect();
      case MsgCode.MSG_49_06:
        _track('email_exists');
        return RegisterShowDialog(MsgCode.MSG_49_06, email: email);
      case MsgCode.MSG_49_13:
        _track('pending_deletion');
        return RegisterShowDialog(MsgCode.MSG_49_13, email: email, params: f.params);
      case MsgCode.MSG_49_11:
        _track('send_failed');
        return RegisterShowDialog(MsgCode.MSG_49_11, email: email);
    }
    // E10: máy chủ lỗi → banner MSG-47-08 (4xx không có MSG: toast nội dung máy chủ trả)
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    _track('server_error');
    return const RegisterNoEffect();
  }

  /// Sự kiện `register_submit` (mục 12).
  void _track(String result) => _analytics.track('register_submit', {'result': result});
}
