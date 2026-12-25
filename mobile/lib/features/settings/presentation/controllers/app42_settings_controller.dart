import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/notifications/data/weekly_reminders.dart';
import 'package:gotogether/features/settings/data/push_registrar.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app42_settings_controller.freezed.dart';
part 'app42_settings_controller.g.dart';

@freezed
abstract class App42State with _$App42State {
  const factory App42State({
    /// STT 1: 4 công tắc; `null` khi đang tải hoặc tải lỗi.
    NotificationSettings? notifications,
    @Default(true) bool notificationsLoading,

    /// E1, E2: banner đầu màn hình (MSG-47-01 / MSG-47-08).
    ErrorBanner? banner,
    @Default(false) bool loggingOut,

    /// Đang liên kết / hủy liên kết Google (chặn bấm lặp).
    @Default(false) bool googleBusy,

    /// Đang hỏi máy chủ ai nhận quyền trưởng nhóm trước khi hiện MSG-42-04.
    @Default(false) bool preparingDeletion,
  }) = _App42State;
}

/// Kết quả liên kết / hủy liên kết Google để màn hình hiện đúng MSG.
sealed class GoogleLinkResult {
  const GoogleLinkResult();
}

/// Xong (liên kết thì toast MSG-42-01), hoặc người dùng đóng hộp chọn tài khoản / lỗi đã hiện banner.
class GoogleLinkDone extends GoogleLinkResult {
  const GoogleLinkDone({this.toastCode});

  final String? toastCode;
}

/// Lỗi hiện bằng popup (MSG-42-02, MSG-03-07) hoặc toast (MSG-42-07).
class GoogleLinkError extends GoogleLinkResult {
  const GoogleLinkError(this.msgCode);

  final String msgCode;
}

/// APP-42 Cài đặt – docs/srs/APP-42.md (thông báo, liên kết Google, đăng xuất).
@riverpod
class App42SettingsController extends _$App42SettingsController {
  @override
  App42State build() {
    unawaited(Future.microtask(load));
    // Người dùng có thể vừa bật thông báo trong Cài đặt điện thoại: đăng ký lại mã của máy
    unawaited(Future.microtask(ref.read(pushRegistrarProvider).sync));
    return const App42State();
  }

  SettingsApi get _api => ref.read(settingsApiProvider);

  Future<void> load() async {
    state = state.copyWith(notificationsLoading: true, banner: null);
    try {
      final s = await guardApi(_api.notificationSettings);
      if (!ref.mounted) return;
      state = state.copyWith(notifications: s, notificationsLoading: false);
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(notificationsLoading: false, banner: ErrorBanner.fromError(e));
    }
  }

  /// AC-01: phản hồi ngay trên giao diện (mục 10), lưu nền; lỗi thì trả công tắc về như cũ và hiện
  /// banner (E1, E2), không lưu lại để gửi sau (QĐ-15).
  Future<void> toggle(NotificationToggle toggle, bool value) async {
    final current = state.notifications;
    if (current == null) return;
    final next = toggle.apply(current, value);
    state = state.copyWith(notifications: next, banner: null);
    ref.read(analyticsTrackerProvider).track('settings_toggle', {
      'type': toggle.analyticsValue,
      'enabled': value,
    });
    try {
      await guardApi(() => _api.updateNotificationSettings(next));
      // APP-39 BR-03, AT-20: nhắc tuần do app tự đặt nên bật / tắt ngay trên máy
      if (toggle == NotificationToggle.newMission) {
        unawaited(ref.read(weeklyRemindersProvider).toggled(enabled: value));
      }
    } on Object catch (e) {
      if (!ref.mounted) return;
      // Chỉ trả lại công tắc vừa gạt; công tắc khác người dùng gạt tiếp trong lúc chờ giữ nguyên.
      final now = state.notifications ?? next;
      state = state.copyWith(
        notifications: toggle.apply(now, !value),
        banner: ErrorBanner.fromError(e),
      );
    }
  }

  /// AC-02, A1: mở hộp chọn tài khoản Google rồi gửi lên máy chủ kiểm tra (BR-02).
  Future<GoogleLinkResult> linkGoogle() async {
    if (state.googleBusy) return const GoogleLinkDone();
    state = state.copyWith(googleBusy: true, banner: null);
    try {
      final String? idToken;
      try {
        idToken = await ref.read(socialSignInProvider).signIn(SocialProvider.google);
      } on SocialSignInException {
        _trackGoogle('link', 'error');
        return const GoogleLinkError(MsgCode.MSG_03_07);
      }
      if (idToken == null) {
        _trackGoogle('link', 'cancel');
        return const GoogleLinkDone();
      }
      final device = await ref.read(loginDeviceProvider.future);
      await guardApi(() => _api.linkGoogle(LinkGoogleRequest(idToken: idToken!, device: device)));
      ref.invalidate(accountSummaryProvider);
      _trackGoogle('link', 'success');
      return const GoogleLinkDone(toastCode: MsgCode.MSG_42_01);
    } on AppFailure catch (f) {
      return _googleFailure('link', f);
    } finally {
      if (ref.mounted) state = state.copyWith(googleBusy: false);
    }
  }

  /// AC-05, A4: đã xác nhận MSG-42-06 thì gỡ liên kết.
  Future<GoogleLinkResult> unlinkGoogle() async {
    if (state.googleBusy) return const GoogleLinkDone();
    state = state.copyWith(googleBusy: true, banner: null);
    try {
      await guardApi(_api.unlinkGoogle);
      ref.invalidate(accountSummaryProvider);
      _trackGoogle('unlink', 'success');
      return const GoogleLinkDone();
    } on AppFailure catch (f) {
      return _googleFailure('unlink', f);
    } finally {
      if (ref.mounted) state = state.copyWith(googleBusy: false);
    }
  }

  /// A3 bước 1, BR-07: nhóm đang làm trưởng và người nhận quyền. `null`: lỗi, đã hiện banner; không
  /// cho xóa tiếp khi chưa báo được hệ quả.
  Future<List<LeadershipHandover>?> leadershipHandovers() async {
    if (state.preparingDeletion) return null;
    state = state.copyWith(preparingDeletion: true, banner: null);
    try {
      return await guardApi(_api.leadershipHandovers);
    } on AppFailure catch (f) {
      if (ref.mounted) state = state.copyWith(banner: ErrorBanner.fromError(f));
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(preparingDeletion: false);
    }
  }

  GoogleLinkResult _googleFailure(String action, AppFailure f) {
    final code = f.msgCode;
    if (code == MsgCode.MSG_42_02 || code == MsgCode.MSG_42_07 || code == MsgCode.MSG_03_07) {
      _trackGoogle(action, code == MsgCode.MSG_42_07 ? 'last_method' : 'rejected');
      return GoogleLinkError(code!);
    }
    // E1, E2: banner MSG-47-01 / MSG-47-08, không thực hiện
    if (ref.mounted) state = state.copyWith(banner: ErrorBanner.fromError(f));
    _trackGoogle(action, 'error');
    return const GoogleLinkDone();
  }

  void _trackGoogle(String action, String result) =>
      ref.read(analyticsTrackerProvider).track('link_google', {'action': action, 'result': result});

  /// A2: hủy phiên ở máy chủ (lỗi mạng / máy chủ vẫn đăng xuất trên máy), rồi xóa phiên trên máy.
  Future<void> logout() async {
    if (state.loggingOut) return;
    state = state.copyWith(loggingOut: true);
    // Máy này thôi nhận push của tài khoản đang đăng xuất (cần phiên còn hiệu lực nên gọi trước)
    await ref.read(pushRegistrarProvider).unregister();
    try {
      await guardApi(_api.logout);
    } on Object {
      // Phiên trên máy chủ tự hết hạn; người dùng vẫn được đăng xuất ngay.
    }
    await ref.read(sessionRepositoryProvider).clear();
  }
}
