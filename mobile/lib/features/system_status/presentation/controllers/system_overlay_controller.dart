import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'system_overlay_controller.freezed.dart';
part 'system_overlay_controller.g.dart';

@freezed
abstract class SystemOverlayState with _$SystemOverlayState {
  const factory SystemOverlayState({
    AppConfig? config,

    /// Banner chung mất mạng (MSG-47-01) / máy chủ lỗi (MSG-47-08) của màn hình đang mở.
    ErrorBanner? banner,

    /// Thao tác chạy lại khi bấm "Thử lại" trên banner.
    Future<void> Function()? retryAction,
    @Default(false) bool bannerRetryFailed,
    @Default(false) bool maintenanceRetryFailed,
    @Default(false) bool optionalUpdateSnoozed,
    @Default(false) bool storeOpenFailed,
  }) = _SystemOverlayState;
}

/// Callback mở cửa hàng ứng dụng (cắm `url_launcher` ở KAN-45; test có thể override).
@Riverpod(keepAlive: true)
Future<bool> Function(String? storeUrl) storeLauncher(Ref ref) =>
    (_) async => false;

/// Quản lý 4 trạng thái dùng chung của APP-47 sau khi màn hình đầu tiên đã hiện (APP-47 BR-11, QĐ-72).
@Riverpod(keepAlive: true)
class SystemOverlayController extends _$SystemOverlayController {
  static const _configTimeout = Duration(seconds: 5);
  static const _snoozeDuration = Duration(days: 7);

  @override
  SystemOverlayState build() => const SystemOverlayState();

  /// Gọi `/public/app-config` ở chế độ nền (sau khi màn hình đầu tiên đã hiện, APP-47 BR-11).
  Future<void> refreshConfig({bool userInitiated = false}) async {
    final platform = ref.read(clientPlatformProvider).apiValue;
    final version = ref.read(appVersionProvider);
    final sw = Stopwatch()..start();
    try {
      final cfg = await guardApi(() => ref.read(systemStatusApiProvider).appConfig(platform))
          .timeout(_configTimeout);
      sw.stop();
      ref.read(analyticsTrackerProvider).track('sys_config_fetched', {
        'ok': true,
        'latencyMs': sw.elapsedMilliseconds,
        'platform': platform,
        'appVersion': version,
      });
      final snoozed = await _isSnoozed(cfg.version.latestVersion);
      state = state.copyWith(
        config: cfg,
        maintenanceRetryFailed: false,
        optionalUpdateSnoozed: snoozed,
      );
    } on Object {
      sw.stop();
      ref.read(analyticsTrackerProvider).track('sys_config_fetched', {
        'ok': false,
        'latencyMs': sw.elapsedMilliseconds,
        'platform': platform,
        'appVersion': version,
      });
      // APP-47 E1: gọi nền thất bại thì bỏ qua. APP-47 E2: user bấm "Thử lại" ở bảo trì thì báo MSG-47-06.
      if (userInitiated) {
        state = state.copyWith(maintenanceRetryFailed: true);
      }
    }
  }

  /// Số lần [showBanner] được gọi, để [retryBanner] biết thao tác thử lại có lỗi tiếp không.
  int _bannerShownCount = 0;

  /// Hiện banner chung lỗi mạng (MSG-47-01) hoặc lỗi máy chủ (MSG-47-08), không khóa app (APP-47
  /// BR-02). [onRetry] là thao tác chạy lại khi bấm "Thử lại" – thường là `retry` của màn hình.
  /// Màn hình nối controller của mình vào đây bằng `ref.listenErrorBanner(...)`.
  void showBanner(ErrorBanner kind, {Future<void> Function()? onRetry}) {
    _bannerShownCount++;
    state = state.copyWith(banner: kind, retryAction: onRetry, bannerRetryFailed: false);
  }

  void dismissBanner() {
    state = state.copyWith(banner: null, retryAction: null, bannerRetryFailed: false);
  }

  /// "Thử lại" trên banner: chạy lại thao tác. Thao tác lại báo lỗi mạng / máy chủ (gọi
  /// [showBanner] lần nữa) hoặc ném lỗi thì giữ banner kèm MSG-47-06; thành công thì ẩn banner.
  Future<void> retryBanner() async {
    final action = state.retryAction;
    if (action == null) {
      dismissBanner();
      return;
    }
    final shownBefore = _bannerShownCount;
    try {
      await action();
    } on Object {
      if (ref.mounted) state = state.copyWith(bannerRetryFailed: true);
      return;
    }
    if (!ref.mounted) return;
    if (_bannerShownCount != shownBefore && state.banner != null) {
      state = state.copyWith(bannerRetryFailed: true);
    } else {
      dismissBanner();
    }
  }

  /// APP-47 BR-06: bấm "Để sau" thì ẩn gợi ý cập nhật trong 7 ngày cho cùng phiên bản.
  Future<void> snoozeOptionalUpdate() async {
    final latest = state.config?.version.latestVersion;
    if (latest != null) {
      await ref.read(localPrefsStorageProvider).saveDismissedUpdate(latest, DateTime.now().toUtc());
    }
    state = state.copyWith(optionalUpdateSnoozed: true);
  }

  Future<void> openStore() async {
    final ok = await ref.read(storeLauncherProvider)(state.config?.version.storeUrl);
    if (!ok) {
      state = state.copyWith(storeOpenFailed: true);
    }
  }

  void dismissStoreError() {
    state = state.copyWith(storeOpenFailed: false);
  }

  Future<bool> _isSnoozed(String latestVersion) async {
    final saved = await ref.read(localPrefsStorageProvider).readDismissedUpdate();
    if (saved == null || saved.version != latestVersion) return false;
    return DateTime.now().toUtc().difference(saved.dismissedAt) < _snoozeDuration;
  }

  /// APP-47 BR-01: thứ tự ưu tiên 1) bảo trì, 2) bắt buộc cập nhật, 3) banner mạng, 4) gợi ý cập nhật.
  String? activeOverlayMsgCode(String currentVersion) {
    final cfg = state.config;
    if (cfg != null && cfg.maintenance.enabled) return MsgCode.MSG_47_02;
    if (cfg != null) {
      final minCmp = compareSemanticVersions(currentVersion, cfg.version.minVersion);
      if (minCmp != null && minCmp < 0) return MsgCode.MSG_47_03;
    }
    if (state.banner case final banner?) return banner.msgCode;
    if (cfg != null && !state.optionalUpdateSnoozed) {
      final latestCmp = compareSemanticVersions(currentVersion, cfg.version.latestVersion);
      if (latestCmp != null && latestCmp < 0) return MsgCode.MSG_47_04;
    }
    return null;
  }

  /// APP-47 BR-03, V-01, NFR-05: giờ kết thúc bảo trì tính theo giờ Việt Nam (UTC+7).
  String formatMaintenanceBody() {
    final endAt = state.config?.maintenance.endAt;
    if (endAt == null || !endAt.isAfter(DateTime.now().toUtc())) {
      // Chưa có giờ kết thúc: chỉ giữ câu cuối của MSG-47-02 (SRS chưa có MSG riêng, BA bổ sung sau)
      return 'Bạn quay lại sau nhé.';
    }
    final formatted = DateFormat('HH:mm dd/MM').format(toVietnamTime(endAt));
    return msgBody(MsgCode.MSG_47_02, {'giờ kết thúc': formatted});
  }
}

/// Nối banner lỗi của một màn hình (thường là `state.banner` của controller) vào banner chung
/// APP-47. Gọi trong `build()` của màn hình:
/// `ref.listenErrorBanner(xxxControllerProvider.select((s) => s.banner), onRetry: _retry);`
extension ErrorBannerListener on WidgetRef {
  void listenErrorBanner(
    ProviderListenable<ErrorBanner?> banner, {
    required Future<void> Function() onRetry,
  }) {
    listen<ErrorBanner?>(banner, (_, next) {
      final overlay = read(systemOverlayControllerProvider.notifier);
      if (next == null) {
        overlay.dismissBanner();
      } else {
        overlay.showBanner(next, onRetry: onRetry);
      }
    });
  }
}
