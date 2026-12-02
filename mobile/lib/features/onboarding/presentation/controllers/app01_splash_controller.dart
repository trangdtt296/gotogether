import 'dart:async';

import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app01_splash_controller.g.dart';

/// Thông báo mang từ APP-01 sang màn hình đích (nếu có).
enum SplashNavNotice { sessionExpired, accountLocked, reconsentRequired }

class SplashRouteTarget {
  const SplashRouteTarget({required this.path, this.notice});

  final String path;
  final SplashNavNotice? notice;
}

class App01SplashState {
  const App01SplashState({this.target});

  final SplashRouteTarget? target;
}

/// Thời gian hiển thị tối thiểu màn hình chờ APP-01 (BR-02); test có thể override.
class SplashTimingConfig {
  const SplashTimingConfig({this.minDisplay = const Duration(milliseconds: 1500)});

  final Duration minDisplay;
}

@Riverpod(keepAlive: true)
SplashTimingConfig splashTimingConfig(Ref ref) => const SplashTimingConfig();

/// Điều phối luồng mở app APP-01 theo hướng local-first (Kiểu A):
/// không gọi API trên Splash, chỉ đọc token & cờ trên máy rồi chuyển sang màn hình đích.
/// Việc xác nhận phiên (401/403), hồ sơ, điều khoản và `/public/app-config` chạy sau khi rời APP-01.
@riverpod
class App01SplashController extends _$App01SplashController {
  int _runEpoch = 0;
  bool _started = false;

  @override
  App01SplashState build() {
    ref.onDispose(() => _runEpoch++);
    return const App01SplashState();
  }

  /// Chạy kiểm tra cục bộ khi mở APP-01. An toàn nếu gọi lặp trong cùng một lần mở màn hình.
  Future<void> start({String openSource = 'icon'}) async {
    if (_started) return;
    _started = true;
    await _run(openSource: openSource);
  }

  /// APP-01 AC-04: đưa app xuống nền khi đang ở APP-01, mở lại chạy lại từ bước đọc phiên cục bộ.
  Future<void> restartOnResume() async {
    if (state.target != null) return;
    state = const App01SplashState();
    await _run(openSource: 'resume');
  }

  Future<void> _run({required String openSource}) async {
    final epoch = ++_runEpoch;
    final timing = ref.read(splashTimingConfigProvider);
    final analytics = ref.read(analyticsTrackerProvider);
    final sw = Stopwatch()..start();

    analytics.track('app_open', {'source': openSource});

    final target = await _resolveLocalTarget();
    if (epoch != _runEpoch) return;

    // APP-01 BR-02: giữ logo tối thiểu minDisplay (1,5 giây) để nhận diện thương hiệu.
    final remaining = timing.minDisplay - sw.elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (epoch != _runEpoch) return;

    sw.stop();
    analytics.track('splash_route', {'target': target.path, 'durationMs': sw.elapsedMilliseconds});
    state = App01SplashState(target: target);
  }

  Future<SplashRouteTarget> _resolveLocalTarget() async {
    final tokens = ref.read(tokenStorageProvider);
    final prefs = ref.read(localPrefsStorageProvider);
    final access = await tokens.readAccessToken();
    final refresh = await tokens.readRefreshToken();
    final hasSession =
        (access != null && access.isNotEmpty) || (refresh != null && refresh.isNotEmpty);

    if (!hasSession) {
      final seen = await prefs.hasSeenOnboarding();
      return SplashRouteTarget(path: seen ? Routes.app03Login : Routes.app02Onboarding);
    }

    final pendingLink = await prefs.consumePendingDeepLink();
    if (pendingLink != null && pendingLink.isNotEmpty) {
      return SplashRouteTarget(path: pendingLink);
    }
    return const SplashRouteTarget(path: Routes.app07Home);
  }
}
