import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_loading_dots.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app01_splash_controller.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockSystemStatusApi extends Mock implements SystemStatusApi;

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

  @override
  Future<bool> hasSeenOnboarding() async => seen;

  @override
  Future<void> markOnboardingSeen() async => seen = true;

  @override
  Future<String?> consumePendingDeepLink() async => null;

  @override
  Future<({DateTime dismissedAt, String version})?> readDismissedUpdate() async => null;
}

AppConfig _okConfig({bool maintenance = false, String minVersion = '0.1.0'}) => AppConfig(
  maintenance: MaintenanceConfig(enabled: maintenance),
  version: VersionConfig(minVersion: minVersion, latestVersion: minVersion),
  splash: const SplashConfig(minDisplayMs: 1500, maxWaitMs: 5000),
  configSchedule: const ConfigScheduleConfig(refreshMinutes: 30, resumeMinutes: 5),
);

void main() {
  late _MockSystemStatusApi systemApi;
  late _MemoryTokens tokens;
  late _MemoryPrefs prefs;

  setUp(() {
    systemApi = _MockSystemStatusApi();
    tokens = _MemoryTokens();
    prefs = _MemoryPrefs();
    when(() => systemApi.appConfig(any())).thenAnswer((_) async => _okConfig());
  });

  Widget buildApp({
    SplashTimingConfig timing = const SplashTimingConfig(minDisplay: Duration(milliseconds: 50)),
  }) {
    return ProviderScope(
      retry: noProviderRetry,
      overrides: [
        appEnvProvider.overrideWithValue(
          const AppEnv(flavor: AppFlavor.prod, apiBaseUrl: 'http://test'),
        ),
        systemStatusApiProvider.overrideWithValue(systemApi),
        tokenStorageProvider.overrideWithValue(tokens),
        localPrefsStorageProvider.overrideWithValue(prefs),
        splashTimingConfigProvider.overrideWithValue(timing),
      ],
      child: const GoTogetherApp(),
    );
  }

  testWidgets(
    'APP-01 §5.1, BR-09 (Kiểu A): đúng nền kem, logo, loading dots và không gọi API trên Splash',
    (tester) async {
      tokens = _MemoryTokens(access: 'a', refresh: 'r');

      await tester.pumpWidget(buildApp());
      await tester.pump();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, GtColors.light.surfacePage);
      expect(find.text('Tuần này mình đi đâu?'), findsOneWidget);
      expect(find.text('Phiên bản 0.1.0'), findsOneWidget);
      expect(find.byType(GtLoadingDots), findsOneWidget);

      // Không gọi /public/app-config khi còn trên APP-01 (BR-11).
      verifyNever(() => systemApi.appConfig(any()));

      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();

      expect(find.text('APP-07 Trang chủ – đang phát triển'), findsOneWidget);
      verify(() => systemApi.appConfig(any())).called(1);
    },
  );

  testWidgets('APP-01 BR-11, BR-12: bảo trì chỉ hiện sau khi rời APP-01 sang APP-07', (
    tester,
  ) async {
    tokens = _MemoryTokens(access: 'a', refresh: 'r');
    when(() => systemApi.appConfig(any())).thenAnswer((_) async => _okConfig(maintenance: true));

    await tester.pumpWidget(buildApp());
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.text(msgCatalog[MsgCode.MSG_47_02]!.title), findsOneWidget);
  });

  testWidgets('APP-01 (Kiểu A): chưa đăng nhập & chưa xem giới thiệu -> vào APP-02', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.text(onboardingPages.first.title), findsOneWidget);
    verify(() => systemApi.appConfig(any())).called(1);
  });

  testWidgets('APP-01 (Kiểu A): chưa đăng nhập & đã xem giới thiệu -> vào APP-03', (tester) async {
    prefs.seen = true;
    await tester.pumpWidget(buildApp());
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.text('APP-03 Đăng nhập – đang phát triển'), findsOneWidget);
  });
}
