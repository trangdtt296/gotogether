import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/launch/app_launch.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/home/presentation/screens/app07_home_screen.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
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
}

class _MemoryPrefs extends LocalPrefsStorage {
  _MemoryPrefs({this.seen = false, this.pendingLink}) : super(const FlutterSecureStorage());

  bool seen;
  String? pendingLink;

  @override
  Future<bool> hasSeenOnboarding() async => seen;

  @override
  Future<String?> consumePendingDeepLink() async {
    final link = pendingLink;
    pendingLink = null;
    return link;
  }

  @override
  Future<({DateTime dismissedAt, String version})?> readDismissedUpdate() async => null;
}

/// Giả lập dữ liệu khôi phục từ bản sao lưu không giải mã được.
class _BrokenTokens extends TokenStorage {
  _BrokenTokens() : super(const FlutterSecureStorage());

  @override
  Future<String?> readAccessToken() => Future.error(StateError('BAD_DECRYPT'));

  @override
  Future<String?> readRefreshToken() => Future.error(StateError('BAD_DECRYPT'));
}

class _BrokenPrefs extends LocalPrefsStorage {
  _BrokenPrefs() : super(const FlutterSecureStorage());

  @override
  Future<bool> hasSeenOnboarding() => Future.error(StateError('BAD_DECRYPT'));
}

void main() {
  group('APP-01 Màn hình chờ: chọn màn hình đầu tiên (BR-05)', () {
    test('AT-01 (APP-01): chưa có phiên, chưa xem giới thiệu → APP-02', () async {
      final path = await resolveLaunchPath(tokens: _MemoryTokens(), prefs: _MemoryPrefs());
      expect(path, Routes.app02Onboarding);
    });

    test('AT-05 (APP-01): chưa có phiên, đã xem giới thiệu → APP-03', () async {
      final path = await resolveLaunchPath(
        tokens: _MemoryTokens(),
        prefs: _MemoryPrefs(seen: true),
      );
      expect(path, Routes.app03Login);
    });

    test('AT-02 (APP-01): có phiên → APP-07', () async {
      final path = await resolveLaunchPath(
        tokens: _MemoryTokens(access: 'a', refresh: 'r'),
        prefs: _MemoryPrefs(seen: true),
      );
      expect(path, Routes.app07Home);
    });

    test('AT-08 (APP-01): chỉ còn refresh token vẫn coi là có phiên → APP-07', () async {
      final path = await resolveLaunchPath(
        tokens: _MemoryTokens(refresh: 'r'),
        prefs: _MemoryPrefs(),
      );
      expect(path, Routes.app07Home);
    });

    test('AT-06 (APP-01): có phiên và có link đang chờ → mở link, link chỉ dùng một lần', () async {
      final prefs = _MemoryPrefs(seen: true, pendingLink: '/missions/42');
      final tokens = _MemoryTokens(access: 'a', refresh: 'r');

      expect(await resolveLaunchPath(tokens: tokens, prefs: prefs), '/missions/42');
      expect(await resolveLaunchPath(tokens: tokens, prefs: prefs), Routes.app07Home);
    });

    test('AT-09 (APP-01): đọc kho bảo mật lỗi thì vẫn chọn được màn hình, không ném lỗi', () async {
      final path = await resolveLaunchPath(tokens: _BrokenTokens(), prefs: _BrokenPrefs());
      expect(path, Routes.app02Onboarding);
    });

    test('AT-07 (APP-01): chưa có phiên thì giữ link đang chờ cho sau khi đăng nhập', () async {
      final prefs = _MemoryPrefs(seen: true, pendingLink: '/missions/42');

      expect(await resolveLaunchPath(tokens: _MemoryTokens(), prefs: prefs), Routes.app03Login);
      expect(prefs.pendingLink, '/missions/42');
    });
  });

  testWidgets('APP-47 BR-11, BR-12: mở thẳng màn hình đầu tiên, bảo trì hiện sau khi đã vào màn', (
    tester,
  ) async {
    final systemApi = _MockSystemStatusApi();
    when(() => systemApi.appConfig(any())).thenAnswer(
      (_) async => const AppConfig(
        maintenance: MaintenanceConfig(enabled: true),
        version: VersionConfig(minVersion: '0.1.0', latestVersion: '0.1.0'),
        configSchedule: ConfigScheduleConfig(refreshMinutes: 30, resumeMinutes: 5),
      ),
    );
    final container = ProviderContainer(
      retry: noProviderRetry,
      overrides: [
        appEnvProvider.overrideWithValue(
          const AppEnv(
            flavor: AppFlavor.prod,
            apiBaseUrl: 'http://test',
            webBaseUrl: 'http://web.test',
            googleServerClientId: '',
            googleIosClientId: '',
            appleSignInEnabled: false,
          ),
        ),
        systemStatusApiProvider.overrideWithValue(systemApi),
        tokenStorageProvider.overrideWithValue(_MemoryTokens(access: 'a', refresh: 'r')),
        localPrefsStorageProvider.overrideWithValue(_MemoryPrefs(seen: true)),
      ],
    );
    addTearDown(container.dispose);
    container.read(launchPathProvider.notifier).set(Routes.app07Home);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoTogetherApp()),
    );
    await tester.pump();

    // Khung hình đầu tiên đã là APP-07, không có màn chờ, chưa gọi cấu hình.
    expect(find.byType(App07HomeScreen), findsOneWidget);
    verifyNever(() => systemApi.appConfig(any()));

    await container.read(systemOverlayControllerProvider.notifier).refreshConfig();
    await tester.pumpAndSettle();

    expect(find.text(msgCatalog[MsgCode.MSG_47_02]!.title), findsOneWidget);
  });
}
