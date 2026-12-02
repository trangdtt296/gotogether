import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app01_splash_controller.dart';

class _MemoryTokens extends TokenStorage {
  _MemoryTokens({this.access, this.refresh}) : super(const FlutterSecureStorage());

  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> save({required String access, required String refresh}) async {
    this.access = access;
    this.refresh = refresh;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

class _MemoryPrefs extends LocalPrefsStorage {
  _MemoryPrefs() : super(const FlutterSecureStorage());

  bool seen = false;
  String? pendingLink;

  @override
  Future<bool> hasSeenOnboarding() async => seen;

  @override
  Future<void> markOnboardingSeen() async => seen = true;

  @override
  Future<String?> readPendingDeepLink() async => pendingLink;

  @override
  Future<void> savePendingDeepLink(String link) async => pendingLink = link;

  @override
  Future<String?> consumePendingDeepLink() async {
    final link = pendingLink;
    pendingLink = null;
    return link;
  }
}

class _RecordingAnalytics implements AnalyticsTracker {
  final events = <(String, Map<String, Object?>)>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) {
    events.add((event, params));
  }
}

void main() {
  late _MemoryTokens tokens;
  late _MemoryPrefs prefs;
  late _RecordingAnalytics analytics;

  setUp(() {
    tokens = _MemoryTokens();
    prefs = _MemoryPrefs();
    analytics = _RecordingAnalytics();
  });

  ProviderContainer createContainer({
    SplashTimingConfig timing = const SplashTimingConfig(minDisplay: Duration.zero),
  }) {
    return ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [
        tokenStorageProvider.overrideWithValue(tokens),
        localPrefsStorageProvider.overrideWithValue(prefs),
        analyticsTrackerProvider.overrideWithValue(analytics),
        splashTimingConfigProvider.overrideWithValue(timing),
      ],
    )..listen(app01SplashControllerProvider, (_, _) {});
  }

  test('APP-01 AC-01 (Kiểu A): chưa đăng nhập & chưa xem giới thiệu -> APP-02', () async {
    final c = createContainer();
    await c.read(app01SplashControllerProvider.notifier).start();

    final state = c.read(app01SplashControllerProvider);
    expect(state.target?.path, Routes.app02Onboarding);
    expect(analytics.events.map((e) => e.$1), containsAll(['app_open', 'splash_route']));
  });

  test('APP-01 (Kiểu A): chưa đăng nhập & đã xem giới thiệu -> APP-03', () async {
    prefs.seen = true;
    final c = createContainer();
    await c.read(app01SplashControllerProvider.notifier).start();

    expect(c.read(app01SplashControllerProvider).target?.path, Routes.app03Login);
  });

  test('APP-01 (Kiểu A): có token cục bộ -> vào thẳng APP-07 không chờ API', () async {
    tokens = _MemoryTokens(access: 'a', refresh: 'r');
    final c = createContainer();
    await c.read(app01SplashControllerProvider.notifier).start();

    expect(c.read(app01SplashControllerProvider).target?.path, Routes.app07Home);
  });

  test('APP-01 Luồng A1 (Kiểu A): có token & có pendingDeepLink -> mở thẳng link', () async {
    tokens = _MemoryTokens(access: 'a', refresh: 'r');
    prefs.pendingLink = '/home';
    final c = createContainer();
    await c.read(app01SplashControllerProvider.notifier).start();

    expect(c.read(app01SplashControllerProvider).target?.path, '/home');
    expect(prefs.pendingLink, isNull);
  });

  test('APP-01 BR-02: giữ màn chờ tối thiểu minDisplay trước khi chuyển màn', () async {
    final c = createContainer(
      timing: const SplashTimingConfig(minDisplay: Duration(milliseconds: 50)),
    );
    final future = c.read(app01SplashControllerProvider.notifier).start();

    await Future<void>.delayed(const Duration(milliseconds: 15));
    expect(c.read(app01SplashControllerProvider).target, isNull);

    await future;
    expect(c.read(app01SplashControllerProvider).target?.path, Routes.app02Onboarding);
  });

  test('APP-01 AC-04: restartOnResume chạy lại kiểm tra cục bộ nếu chưa rời APP-01', () async {
    final c = createContainer(
      timing: const SplashTimingConfig(minDisplay: Duration(milliseconds: 40)),
    );
    unawaited(c.read(app01SplashControllerProvider.notifier).start());
    await Future<void>.delayed(const Duration(milliseconds: 10));

    await tokens.save(access: 'a', refresh: 'r');
    prefs.seen = true;
    await c.read(app01SplashControllerProvider.notifier).restartOnResume();

    expect(c.read(app01SplashControllerProvider).target?.path, Routes.app07Home);
    expect(analytics.events.where((e) => e.$1 == 'app_open').length, 2);
  });
}
