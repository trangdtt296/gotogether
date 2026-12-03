import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'system_overlay_controller.g.dart';

enum SystemBannerKind { network, serverError }

class SystemOverlayState {
  const SystemOverlayState({
    this.config,
    this.banner,
    this.retryAction,
    this.bannerRetryFailed = false,
    this.maintenanceRetryFailed = false,
    this.optionalUpdateSnoozed = false,
    this.storeOpenFailed = false,
  });

  final AppConfig? config;
  final SystemBannerKind? banner;
  final Future<void> Function()? retryAction;
  final bool bannerRetryFailed;
  final bool maintenanceRetryFailed;
  final bool optionalUpdateSnoozed;
  final bool storeOpenFailed;

  SystemOverlayState copyWith({
    AppConfig? config,
    SystemBannerKind? banner,
    bool clearBanner = false,
    Future<void> Function()? retryAction,
    bool? bannerRetryFailed,
    bool? maintenanceRetryFailed,
    bool? optionalUpdateSnoozed,
    bool? storeOpenFailed,
  }) {
    return SystemOverlayState(
      config: config ?? this.config,
      banner: clearBanner ? null : (banner ?? this.banner),
      retryAction: clearBanner ? null : (retryAction ?? this.retryAction),
      bannerRetryFailed: !clearBanner && (bannerRetryFailed ?? this.bannerRetryFailed),
      maintenanceRetryFailed: maintenanceRetryFailed ?? this.maintenanceRetryFailed,
      optionalUpdateSnoozed: optionalUpdateSnoozed ?? this.optionalUpdateSnoozed,
      storeOpenFailed: storeOpenFailed ?? this.storeOpenFailed,
    );
  }
}

/// Callback mở cửa hàng ứng dụng (cắm `url_launcher` ở KAN-45; test có thể override).
@Riverpod(keepAlive: true)
Future<bool> Function(String? storeUrl) storeLauncher(Ref ref) =>
    (_) async => false;

/// Nền tảng gửi lên `/public/app-config?platform=...`.
@Riverpod(keepAlive: true)
String clientPlatformName(Ref ref) =>
    defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

/// Quản lý 4 trạng thái dùng chung của APP-47 sau khi màn hình đầu tiên đã hiện (APP-47 BR-11, QĐ-72).
@Riverpod(keepAlive: true)
class SystemOverlayController extends _$SystemOverlayController {
  static const _configTimeout = Duration(seconds: 5);
  static const _snoozeDuration = Duration(days: 7);

  @override
  SystemOverlayState build() => const SystemOverlayState();

  /// Gọi `/public/app-config` ở chế độ nền (sau khi màn hình đầu tiên đã hiện, APP-47 BR-11).
  Future<void> refreshConfig({bool userInitiated = false}) async {
    final platform = ref.read(clientPlatformNameProvider);
    final version = ref.read(appVersionProvider);
    final sw = Stopwatch()..start();
    try {
      final cfg = await ref
          .read(systemStatusApiProvider)
          .appConfig(platform)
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

  /// Hiện banner lỗi mạng (MSG-47-01) hoặc lỗi máy chủ (MSG-47-08) không khóa app.
  void showBanner(SystemBannerKind kind, {Future<void> Function()? onRetry}) {
    state = state.copyWith(banner: kind, retryAction: onRetry, bannerRetryFailed: false);
  }

  void dismissBanner() {
    state = state.copyWith(clearBanner: true);
  }

  Future<void> retryBanner() async {
    final action = state.retryAction;
    if (action == null) {
      dismissBanner();
      return;
    }
    try {
      await action();
      dismissBanner();
    } on Object {
      state = state.copyWith(bannerRetryFailed: true);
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
    if (state.banner == SystemBannerKind.network) return MsgCode.MSG_47_01;
    if (state.banner == SystemBannerKind.serverError) return MsgCode.MSG_47_08;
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
      return 'Bạn quay lại sau nhé.';
    }
    final vnTime = endAt.toUtc().add(const Duration(hours: 7));
    final formatted = DateFormat('HH:mm dd/MM').format(vnTime);
    return msgCatalog[MsgCode.MSG_47_02]!.body.replaceAll('{giờ kết thúc}', formatted);
  }
}
