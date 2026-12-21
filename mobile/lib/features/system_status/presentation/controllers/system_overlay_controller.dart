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
import 'package:url_launcher/url_launcher.dart';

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

    /// Đường dẫn màn hình đang mở (do SystemOverlayHost cập nhật), để hoãn thông báo ở giữa luồng
    /// làm nhiệm vụ (BR-05).
    String? currentPath,
    int? currentGroupId,

    /// Mã nhiệm vụ có lượt làm bị hủy vì bảo trì bật giữa chừng (BR-05); hết bảo trì thì app đưa
    /// người dùng về màn nhiệm vụ để làm lại từ check-in.
    int? voidedMissionId,
    int? voidedGroupId,
  }) = _SystemOverlayState;
}

/// Đường dẫn cửa hàng đóng gói sẵn trong app, dùng khi cấu hình không có (APP-47 V-03).
/// iOS chưa có mã App Store nên chưa có đường dẫn dự phòng: cấu hình ADM-22 phải điền.
const _bundledAndroidStoreUrl =
    'https://play.google.com/store/apps/details?id=vn.gotogether.gotogether';

/// Mở cửa hàng ứng dụng (APP-47 AC-03, V-03); trả `false` khi không mở được (E4). Test override được.
@Riverpod(keepAlive: true)
Future<bool> Function(String? storeUrl) storeLauncher(Ref ref) {
  final platform = ref.watch(clientPlatformProvider);
  return (storeUrl) async {
    final configured = storeUrl?.trim();
    final raw = (configured != null && configured.isNotEmpty)
        ? configured
        : (platform == ClientPlatform.android ? _bundledAndroidStoreUrl : null);
    final uri = raw == null ? null : Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  };
}

/// Quản lý 4 trạng thái dùng chung của APP-47 sau khi màn hình đầu tiên đã hiện (APP-47 BR-11, QĐ-72).
@Riverpod(keepAlive: true)
class SystemOverlayController extends _$SystemOverlayController {
  static const _configTimeout = Duration(seconds: 5);
  static const _snoozeDuration = Duration(days: 7);

  @override
  SystemOverlayState build() {
    ref.onDispose(() => _timer?.cancel());
    return const SystemOverlayState();
  }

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
      _voidAttemptIfMaintenance();
      _scheduleNext(Duration(minutes: cfg.configSchedule.refreshMinutes));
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
      // E1: thử lại ở lần kiểm tra kế tiếp theo BR-08 (chưa có cấu hình thì dùng mặc định 30 phút)
      _scheduleNext(Duration(minutes: state.config?.configSchedule.refreshMinutes ?? 30));
    }
  }

  Timer? _timer;
  DateTime? _pausedAt;

  /// APP-47 BR-08: gọi lại cấu hình định kỳ khi app đang mở. Mỗi lần gọi xong hẹn lần kế tiếp.
  void _scheduleNext(Duration after) {
    _timer?.cancel();
    if (after <= Duration.zero) return;
    _timer = Timer(after, () => unawaited(refreshConfig()));
  }

  /// App xuống nền (BR-08): ghi mốc để biết lúc quay lại đã quá hạn hay chưa.
  void onAppPaused() => _pausedAt = DateTime.now();

  /// App quay lại màn hình trước mặt: gọi lại cấu hình nếu đã ở nền quá `resumeMinutes` (mặc định 5).
  void onAppResumed() {
    final paused = _pausedAt;
    _pausedAt = null;
    if (paused == null) return;
    final limit = Duration(minutes: state.config?.configSchedule.resumeMinutes ?? 5);
    if (DateTime.now().difference(paused) > limit) unawaited(refreshConfig());
  }

  /// APP-47 BR-10: bảo trì hoặc bắt buộc cập nhật đang hiện thì app dừng mọi lệnh gọi máy chủ khác.
  bool get blocksApiCalls {
    final code = activeOverlayMsgCode(ref.read(appVersionProvider));
    return code == MsgCode.MSG_47_02 || code == MsgCode.MSG_47_03;
  }

  /// Ghi `sys_overlay_shown` khi một thông báo mới hiện (màn hình đang mở: [screen]).
  void trackShown(String msgCode, String screen) {
    ref.read(analyticsTrackerProvider).track('sys_overlay_shown', {
      'msg': msgCode,
      'screen': screen,
    });
  }

  /// Ghi `sys_overlay_action` khi bấm nút trên banner hoặc hộp thoại.
  void trackAction(String msgCode, String button) {
    ref.read(analyticsTrackerProvider).track('sys_overlay_action', {
      'msg': msgCode,
      'button': button,
    });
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
    final platform = ref.read(clientPlatformProvider).apiValue;
    final ok = await ref.read(storeLauncherProvider)(state.config?.version.storeUrl);
    if (!ok) {
      state = state.copyWith(storeOpenFailed: true);
      return;
    }
    ref.read(analyticsTrackerProvider).track('sys_update_store_opened', {
      'platform': platform,
      'targetVersion': state.config?.version.latestVersion,
    });
  }

  void dismissStoreError() {
    state = state.copyWith(storeOpenFailed: false);
  }

  Future<bool> _isSnoozed(String latestVersion) async {
    final saved = await ref.read(localPrefsStorageProvider).readDismissedUpdate();
    if (saved == null || saved.version != latestVersion) return false;
    return DateTime.now().toUtc().difference(saved.dismissedAt) < _snoozeDuration;
  }

  /// APP-47 BR-05: giai đoạn của luồng làm nhiệm vụ theo đường dẫn: APP-17 check-in, APP-18 chụp,
  /// APP-19 duyệt ảnh (đang giữa lượt) và APP-20 kết quả.
  static final _missionFlowPath = RegExp(r'^/missions/(\d+)/(checkin|capture|review|done)$');

  static ({int missionId, bool inAttempt})? _missionFlow(String? path) {
    final m = path == null ? null : _missionFlowPath.firstMatch(path);
    if (m == null) return null;
    return (missionId: int.parse(m.group(1)!), inAttempt: m.group(2) != 'done');
  }

  /// Màn hình đang mở đổi (BR-05). Bảo trì bật mà người dùng đang ở APP-17 đến APP-19 thì lượt đó
  /// bị hủy; hết bảo trì mà vẫn chưa rời luồng thì app đưa về APP-17 để check-in lại.
  void setCurrentPath(String path, {int? groupId}) {
    if (state.currentPath == path && state.currentGroupId == groupId) return;
    state = state.copyWith(currentPath: path, currentGroupId: groupId);
    // Đã rời luồng (không còn ở APP-17 đến APP-19) thì không còn lượt cần làm lại
    if (!(_missionFlow(path)?.inAttempt ?? false)) {
      state = state.copyWith(voidedMissionId: null, voidedGroupId: null);
    }
    _voidAttemptIfMaintenance();
  }

  void _voidAttemptIfMaintenance() {
    final maintenance = state.config?.maintenance.enabled ?? false;
    final flow = _missionFlow(state.currentPath);
    if (maintenance && flow != null && flow.inAttempt) {
      state = state.copyWith(voidedMissionId: flow.missionId, voidedGroupId: state.currentGroupId);
    }
  }

  /// Host đã đưa người dùng về nhiệm vụ để làm lại (BR-05).
  void clearVoidedMission() => state = state.copyWith(voidedMissionId: null, voidedGroupId: null);

  /// APP-47 BR-01: thứ tự ưu tiên 1) bảo trì, 2) bắt buộc cập nhật, 3) banner mạng, 4) gợi ý cập nhật.
  /// BR-05: bắt buộc cập nhật hoãn ở APP-17 đến APP-19, gợi ý cập nhật hoãn ở APP-17 đến APP-20;
  /// bảo trì thì hiện ngay.
  String? activeOverlayMsgCode(String currentVersion) {
    final cfg = state.config;
    final flow = _missionFlow(state.currentPath);
    if (cfg != null && cfg.maintenance.enabled) return MsgCode.MSG_47_02;
    if (cfg != null) {
      final minCmp = compareSemanticVersions(currentVersion, cfg.version.minVersion);
      if (minCmp != null && minCmp < 0 && !(flow?.inAttempt ?? false)) return MsgCode.MSG_47_03;
    }
    if (state.banner case final banner?) return banner.msgCode;
    if (cfg != null && !state.optionalUpdateSnoozed && flow == null) {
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
