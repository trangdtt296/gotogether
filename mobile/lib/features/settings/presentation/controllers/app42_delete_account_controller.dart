import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app42_delete_account_controller.freezed.dart';
part 'app42_delete_account_controller.g.dart';

/// Bảng xác thực lại khi xóa tài khoản (APP-42 STT 12, MSG-42-11, BR-10).
@freezed
abstract class DeleteAccountState with _$DeleteAccountState {
  const factory DeleteAccountState({
    @Default(false) bool sending,
    @Default(false) bool submitting,

    /// Tài khoản chưa có mật khẩu: đã gửi mã, mở 6 ô nhập.
    @Default(false) bool codeSent,

    /// Giờ trên máy được bấm "Gửi lại mã".
    DateTime? resendAvailableAt,

    /// Dòng báo lỗi trong bảng: MSG-42-12, MSG-04-02, MSG-04-03, MSG-04-05.
    String? error,

    /// E1, E2: banner đầu màn hình.
    ErrorBanner? banner,
  }) = _DeleteAccountState;
}

/// Kết quả bấm "Xác nhận xóa".
sealed class DeleteAccountResult {
  const DeleteAccountResult();
}

/// Đã chờ xóa, phiên trên máy đã xóa: về APP-03 kèm toast MSG-42-05.
class DeleteAccountDone extends DeleteAccountResult {
  const DeleteAccountDone();
}

/// Sai mật khẩu quá số lần: popup MSG-51-04.
class DeleteAccountLocked extends DeleteAccountResult {
  const DeleteAccountLocked(this.params);

  final Map<String, dynamic> params;
}

/// Lỗi đã hiện trong bảng hoặc banner.
class DeleteAccountNoEffect extends DeleteAccountResult {
  const DeleteAccountNoEffect();
}

/// Lỗi gửi mã cần popup (MSG-04-09).
class DeleteAccountDialog extends DeleteAccountResult {
  const DeleteAccountDialog(this.msgCode);

  final String msgCode;
}

@riverpod
class App42DeleteAccountController extends _$App42DeleteAccountController {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  SettingsApi get _api => ref.read(settingsApiProvider);

  /// BR-10: tài khoản chưa có mật khẩu bấm "Gửi mã" / "Gửi lại mã".
  Future<DeleteAccountResult> sendCode() async {
    if (state.sending) return const DeleteAccountNoEffect();
    state = state.copyWith(sending: true, error: null, banner: null);
    try {
      final device = await ref.read(loginDeviceProvider.future);
      final sent = await guardApi(() => _api.sendDeletionOtp(DeviceOnlyRequest(device: device)));
      if (!ref.mounted) return const DeleteAccountNoEffect();
      // Đếm ngược theo khoảng máy chủ trả về, tính từ giờ trên máy (tránh lệch đồng hồ)
      final wait = sent.resendAvailableAt.difference(sent.codeSentAt);
      state = state.copyWith(codeSent: true, resendAvailableAt: DateTime.now().add(wait));
      return const DeleteAccountNoEffect();
    } on AppFailure catch (f) {
      if (!ref.mounted) return const DeleteAccountNoEffect();
      if (f.msgCode == MsgCode.MSG_04_09) return const DeleteAccountDialog(MsgCode.MSG_04_09);
      if (f.msgCode == MsgCode.MSG_04_05) {
        state = state.copyWith(error: f.message);
        return const DeleteAccountNoEffect();
      }
      state = state.copyWith(banner: ErrorBanner.fromError(f));
      return const DeleteAccountNoEffect();
    } finally {
      if (ref.mounted) state = state.copyWith(sending: false);
    }
  }

  /// AC-12: gửi mật khẩu hoặc mã; đúng thì xóa phiên trên máy (A3 bước 3).
  Future<DeleteAccountResult> submit({String? password, String? code}) async {
    if (state.submitting) return const DeleteAccountNoEffect();
    state = state.copyWith(submitting: true, error: null, banner: null);
    try {
      final device = await ref.read(loginDeviceProvider.future);
      await guardApi(
        () => _api.deleteAccount(
          DeleteAccountRequest(password: password, code: code, device: device),
        ),
      );
      ref.read(analyticsTrackerProvider).track('account_delete');
      await ref.read(sessionRepositoryProvider).clear();
      return const DeleteAccountDone();
    } on AppFailure catch (f) {
      if (!ref.mounted) return const DeleteAccountNoEffect();
      switch (f.msgCode) {
        case MsgCode.MSG_42_12:
        case MsgCode.MSG_04_02:
        case MsgCode.MSG_04_03:
          // Báo trong bảng, giữ nguyên nội dung đã nhập
          state = state.copyWith(error: f.message);
          return const DeleteAccountNoEffect();
        case MsgCode.MSG_51_04:
          return DeleteAccountLocked(f.params);
      }
      state = state.copyWith(banner: ErrorBanner.fromError(f));
      return const DeleteAccountNoEffect();
    } finally {
      if (ref.mounted) state = state.copyWith(submitting: false);
    }
  }

  void clearError() {
    if (state.error != null) state = state.copyWith(error: null);
  }
}
