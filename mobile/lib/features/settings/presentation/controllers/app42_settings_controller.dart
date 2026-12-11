import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/network/api_guard.dart';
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
  }) = _App42State;
}

/// APP-42 Cài đặt – docs/srs/APP-42.md (đợt 1: thông báo, đăng xuất).
@riverpod
class App42SettingsController extends _$App42SettingsController {
  @override
  App42State build() {
    unawaited(Future.microtask(load));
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

  /// A2: hủy phiên ở máy chủ (lỗi mạng / máy chủ vẫn đăng xuất trên máy), rồi xóa phiên trên máy.
  Future<void> logout() async {
    if (state.loggingOut) return;
    state = state.copyWith(loggingOut: true);
    try {
      await guardApi(_api.logout);
    } on Object {
      // Phiên trên máy chủ tự hết hạn; người dùng vẫn được đăng xuất ngay.
    }
    await ref.read(sessionRepositoryProvider).clear();
  }
}
