import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app04_otp_controller.freezed.dart';
part 'app04_otp_controller.g.dart';

/// Tham số khi mở APP-04 (truyền qua `extra` của go_router).
class App04OtpArgs {
  const App04OtpArgs({required this.sent, required this.flow, this.canChangeEmail = true});

  /// Mã vừa gửi ở APP-49 / APP-48.
  final OtpSent sent;
  final OtpFlow flow;

  /// Mục 6 STT 5: ẩn "Đổi email" khi mở từ APP-48 lúc đang đăng nhập (A4 của APP-48).
  final bool canChangeEmail;
}

/// Banner đầu màn hình (E8): mất mạng (MSG-04-07 dùng MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
enum OtpBanner { network, server }

/// Thao tác cần chạy lại khi bấm "Thử lại" trên banner.
enum OtpAction { verify, resend }

@freezed
abstract class App04OtpState with _$App04OtpState {
  const factory App04OtpState({
    /// Email nhận mã (mục 6 STT 4).
    required String email,

    /// Theo đồng hồ máy: lúc được bấm "Gửi lại mã" (BR-02).
    required DateTime resendAt,

    /// Theo đồng hồ máy: lúc mã hiện tại được gửi (sự kiện `otp_verify`).
    required DateTime codeSentAt,

    /// Thời hạn mã (phút) cho gợi ý mục 6 STT 9 (theo ADM-22, không ghi cứng).
    required int codeTtlMinutes,
    @Default('') String code,

    /// Mục 6 STT 10: đủ 6 số, đang chờ máy chủ.
    @Default(false) bool isVerifying,
    @Default(false) bool isResending,

    /// Mục 6 STT 7: dòng báo lỗi dưới 6 ô (MSG-04-01, 02, 03, 05).
    String? error,

    /// E1: gõ tiếp thì xóa mã cũ, nhập lại từ ô đầu.
    @Default(false) bool restartOnInput,

    /// E2, E3: mã đã bị hủy / hết hạn, "Gửi lại mã" bấm được ngay.
    @Default(false) bool resendUnlocked,
    OtpBanner? banner,
    OtpAction? lastAction,

    /// Số lần đã bấm "Gửi lại mã" thành công (sự kiện `otp_resend`).
    @Default(0) int resendCount,
  }) = _App04OtpState;
}

/// Việc màn hình phải làm sau một thao tác.
sealed class OtpEffect {
  const OtpEffect();
}

class OtpNoEffect extends OtpEffect {
  const OtpNoEffect();
}

/// Mã đúng: luồng 1 → APP-52, luồng 2 → APP-50 (BR-06).
class OtpVerified extends OtpEffect {
  const OtpVerified(this.session);

  final VerifyOtpResponse session;
}

/// Đã gửi mã mới: toast MSG-04-04, xóa các ô (A1).
class OtpResent extends OtpEffect {
  const OtpResent(this.email);

  final String email;
}

/// Popup MSG-01-05 (E6), MSG-04-09 (E7).
class OtpShowDialog extends OtpEffect {
  const OtpShowDialog(this.msgCode);

  final String msgCode;
}

/// Điều phối APP-04: tự kiểm tra khi đủ 6 số (BR-05), gửi lại mã (A1), đổi mã lỗi của máy chủ thành
/// state và [OtpEffect].
@riverpod
class App04OtpController extends _$App04OtpController {
  static const _codeLength = 6;

  @override
  App04OtpState build(App04OtpArgs args) {
    final now = DateTime.now();
    return _fromSent(
      args.sent,
      App04OtpState(email: args.sent.email, resendAt: now, codeSentAt: now, codeTtlMinutes: 0),
    );
  }

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  String get _purpose => args.flow.analyticsValue;

  /// Thời điểm của máy chủ đổi sang đồng hồ máy bằng độ lệch so với lúc gửi mã, tránh lệch giờ.
  App04OtpState _fromSent(OtpSent sent, App04OtpState base) {
    final now = DateTime.now();
    final resendIn = sent.resendAvailableAt.difference(sent.codeSentAt);
    final ttl = sent.codeExpiresAt.difference(sent.codeSentAt);
    return base.copyWith(
      email: sent.email,
      codeSentAt: now,
      resendAt: now.add(resendIn.isNegative ? Duration.zero : resendIn),
      codeTtlMinutes: (ttl.inSeconds / 60).round(),
    );
  }

  /// Sự kiện `otp_view` (mục 13).
  void trackView() => _analytics.track('otp_view', {
    'purpose': _purpose,
    'source': args.flow == OtpFlow.register ? 'APP-49' : 'APP-48',
  });

  /// Sự kiện `otp_change` (mục 13): bấm "Đổi email" hoặc quay lại (AC-05, AC-06).
  void trackChange() => _analytics.track('otp_change', {'purpose': _purpose});

  void dismissBanner() => state = state.copyWith(banner: null);

  /// AC-01, AC-02, AC-03: nội dung 6 ô đổi. Nhập lại sau lỗi thì ẩn dòng báo lỗi.
  void onCodeChanged(String code) {
    if (code == state.code) return;
    state = state.copyWith(
      code: code,
      restartOnInput: false,
      error: state.restartOnInput ? null : state.error,
    );
  }

  /// BR-05, V-01: đủ 6 số thì tự gửi máy chủ kiểm tra, không có nút "Xác nhận".
  Future<OtpEffect> verify() async {
    final code = state.code;
    if (code.length != _codeLength || state.isVerifying) return const OtpNoEffect();
    state = state.copyWith(isVerifying: true, banner: null, lastAction: OtpAction.verify);
    try {
      final session = await guardApi(
        () => ref
            .read(authApiProvider)
            .verifyOtp(VerifyOtpRequest(email: state.email, flow: args.flow, code: code)),
      );
      _trackVerify('success');
      return OtpVerified(session);
    } on AppFailure catch (f) {
      return _handleVerifyFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isVerifying: false);
    }
  }

  OtpEffect _handleVerifyFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E8, V-08: banner, giữ nguyên các số đã nhập để thử lại
      state = state.copyWith(banner: OtpBanner.network);
      return const OtpNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_04_01:
        // E1, V-02: viền báo lỗi, rung nhẹ, kèm số lần thử còn lại
        _showError(f.message);
        _trackVerify('wrong');
        return const OtpNoEffect();
      case MsgCode.MSG_04_02:
        // E2, V-03, AT-02: mã bị hủy, "Gửi lại mã" bấm được ngay
        _showError(f.message, unlockResend: true);
        _trackVerify('cancelled');
        return const OtpNoEffect();
      case MsgCode.MSG_04_03:
        // E3, V-04, AT-03: mã hết hạn, không chuyển màn hình
        _showError(f.message, unlockResend: true);
        _trackVerify('expired');
        return const OtpNoEffect();
      case MsgCode.MSG_48_03:
        // Luồng 2: tài khoản không còn (xóa giữa chừng)
        _showError(f.message);
        _trackVerify('wrong');
        return const OtpNoEffect();
      case MsgCode.MSG_01_05:
        // E6, V-07: luồng 2, tài khoản bị khóa do vi phạm
        _trackVerify('locked');
        return const OtpShowDialog(MsgCode.MSG_01_05);
    }
    state = state.copyWith(banner: OtpBanner.server);
    return const OtpNoEffect();
  }

  /// AC-04: bấm "Gửi lại mã" (A1).
  Future<OtpEffect> resend() async {
    if (state.isResending || state.isVerifying) return const OtpNoEffect();
    state = state.copyWith(isResending: true, banner: null, lastAction: OtpAction.resend);
    try {
      final request = ResendOtpRequest(
        email: state.email,
        flow: args.flow,
        device: await ref.read(loginDeviceProvider.future),
      );
      final sent = await guardApi(() => ref.read(authApiProvider).resendOtp(request));
      // A1 bước 2: mã cũ hết hiệu lực, xóa các ô, đếm ngược lại
      state = _fromSent(
        sent,
        state.copyWith(
          code: '',
          error: null,
          restartOnInput: false,
          resendUnlocked: false,
          resendCount: state.resendCount + 1,
        ),
      );
      // "Lần gửi thứ mấy": lần gửi đầu ở APP-49 / APP-48 là lần 1
      _analytics.track('otp_resend', {'purpose': _purpose, 'attempt': state.resendCount + 1});
      return OtpResent(sent.email);
    } on AppFailure catch (f) {
      if (f.kind == FailureKind.network) {
        state = state.copyWith(banner: OtpBanner.network); // E8
        return const OtpNoEffect();
      }
      switch (f.msgCode) {
        case MsgCode.MSG_04_05:
          // E4, V-05, AT-01: dưới các ô, kèm số phút phải chờ
          _showError(f.message);
          return const OtpNoEffect();
        case MsgCode.MSG_04_09:
          return const OtpShowDialog(MsgCode.MSG_04_09); // E7
        case MsgCode.MSG_01_05:
          return const OtpShowDialog(MsgCode.MSG_01_05);
        case MsgCode.MSG_48_03:
          _showError(f.message);
          return const OtpNoEffect();
      }
      state = state.copyWith(banner: OtpBanner.server);
      return const OtpNoEffect();
    } finally {
      if (ref.mounted) state = state.copyWith(isResending: false);
    }
  }

  /// "Thử lại" trên banner: chạy lại thao tác vừa lỗi.
  Future<OtpEffect> retry() => state.lastAction == OtpAction.resend ? resend() : verify();

  void _showError(String? message, {bool unlockResend = false}) {
    state = state.copyWith(
      error: message,
      restartOnInput: true,
      resendUnlocked: state.resendUnlocked || unlockResend,
    );
  }

  /// Sự kiện `otp_verify` (mục 13).
  void _trackVerify(String result) => _analytics.track('otp_verify', {
    'purpose': _purpose,
    'result': result,
    'seconds_since_sent': DateTime.now().difference(state.codeSentAt).inSeconds,
  });
}
