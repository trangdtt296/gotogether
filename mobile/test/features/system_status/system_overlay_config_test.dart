import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/system_block_interceptor.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
import 'package:gotogether/features/system_status/domain/health_status.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';

class _FakeApi implements SystemStatusApi {
  AppConfig? config;
  int calls = 0;

  @override
  Future<AppConfig> appConfig(String platform) async {
    calls++;
    return config ?? (throw DioException(requestOptions: RequestOptions()));
  }

  @override
  Future<HealthStatus> health() => throw UnimplementedError();
}

class _MemoryPrefs extends LocalPrefsStorage {
  _MemoryPrefs() : super(const FlutterSecureStorage());

  ({String version, DateTime dismissedAt})? dismissed;

  @override
  Future<({String version, DateTime dismissedAt})?> readDismissedUpdate() async => dismissed;

  @override
  Future<void> saveDismissedUpdate(String version, DateTime at) async =>
      dismissed = (version: version, dismissedAt: at);
}

class _Analytics implements AnalyticsTracker {
  final events = <String>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) => events.add(event);
}

AppConfig _config({
  bool maintenance = false,
  String min = '0.1.0',
  String latest = '0.1.0',
  String? storeUrl,
}) => AppConfig(
  maintenance: MaintenanceConfig(enabled: maintenance),
  version: VersionConfig(minVersion: min, latestVersion: latest, storeUrl: storeUrl),
  configSchedule: const ConfigScheduleConfig(refreshMinutes: 30, resumeMinutes: 5),
);

void main() {
  late _FakeApi api;
  late _MemoryPrefs prefs;
  late _Analytics analytics;
  late ProviderContainer container;
  var storeOpens = <String?>[];
  var storeResult = true;

  setUp(() {
    api = _FakeApi();
    prefs = _MemoryPrefs();
    analytics = _Analytics();
    storeOpens = [];
    storeResult = true;
    container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [
        systemStatusApiProvider.overrideWithValue(api),
        localPrefsStorageProvider.overrideWithValue(prefs),
        analyticsTrackerProvider.overrideWithValue(analytics),
        clientPlatformProvider.overrideWithValue(ClientPlatform.android),
        appVersionProvider.overrideWithValue('1.2.0'),
        storeLauncherProvider.overrideWithValue((url) async {
          storeOpens.add(url);
          return storeResult;
        }),
      ],
    );
  });

  SystemOverlayController overlay() => container.read(systemOverlayControllerProvider.notifier);
  SystemOverlayState state() => container.read(systemOverlayControllerProvider);

  group('Thứ tự ưu tiên và so sánh phiên bản (BR-01, BR-07)', () {
    test('bảo trì thắng bắt buộc cập nhật', () async {
      api.config = _config(maintenance: true, min: '2.0.0', latest: '2.0.0');
      await overlay().refreshConfig();
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_02);
    });

    test('bắt buộc cập nhật thắng banner mạng; 1.2.0 < 1.10.0 theo từng phần số', () async {
      api.config = _config(min: '1.10.0', latest: '1.10.0');
      await overlay().refreshConfig();
      overlay().showBanner(ErrorBanner.network);
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);
    });

    test('chỉ có bản mới hơn thì gợi ý MSG-47-04', () async {
      api.config = _config(latest: '1.3.0');
      await overlay().refreshConfig();
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_04);
    });

    test('V-02: số phiên bản sai định dạng thì bỏ qua', () async {
      api.config = _config(min: 'abc', latest: '1.x');
      await overlay().refreshConfig();
      expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);
    });
  });

  group('Gọi cấu hình (E1, BR-06, BR-10)', () {
    test('E1: gọi nền thất bại thì không hiện gì', () async {
      await overlay().refreshConfig();
      expect(state().config, isNull);
      expect(state().maintenanceRetryFailed, isFalse);
      expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);
    });

    test('E2: bấm "Thử lại" ở bảo trì mà thất bại thì báo MSG-47-06', () async {
      await overlay().refreshConfig(userInitiated: true);
      expect(state().maintenanceRetryFailed, isTrue);
    });

    test('BR-06: "Để sau" thì không gợi ý lại trong 7 ngày cho cùng số phiên bản', () async {
      api.config = _config(latest: '1.3.0');
      await overlay().refreshConfig();
      await overlay().snoozeOptionalUpdate();
      expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);

      // Mở lại app: vẫn trong 7 ngày
      await overlay().refreshConfig();
      expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);

      // Quá 7 ngày thì gợi ý lại
      prefs.dismissed = (
        version: '1.3.0',
        dismissedAt: DateTime.now().toUtc().subtract(const Duration(days: 8)),
      );
      await overlay().refreshConfig();
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_04);

      // Có số phiên bản mới hơn thì đếm lại từ đầu
      prefs.dismissed = (version: '1.3.0', dismissedAt: DateTime.now().toUtc());
      api.config = _config(latest: '1.4.0');
      await overlay().refreshConfig();
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_04);
    });

    test('BR-10: chỉ chặn lệnh gọi khi bảo trì / bắt buộc cập nhật', () async {
      expect(overlay().blocksApiCalls, isFalse);
      api.config = _config(latest: '1.3.0');
      await overlay().refreshConfig();
      expect(overlay().blocksApiCalls, isFalse);
      api.config = _config(maintenance: true);
      await overlay().refreshConfig();
      expect(overlay().blocksApiCalls, isTrue);
    });

    test('BR-08: về từ nền sau hơn 5 phút mới gọi lại cấu hình', () async {
      api.config = _config();
      await overlay().refreshConfig();
      expect(api.calls, 1);

      overlay()
        ..onAppPaused()
        ..onAppResumed();
      await Future<void>.delayed(Duration.zero);
      expect(api.calls, 1);
    });
  });

  group('Cập nhật và đo lường (AC-03, E4)', () {
    test('Mở được cửa hàng: ghi sys_update_store_opened, không báo lỗi', () async {
      api.config = _config(min: '2.0.0', latest: '2.0.0', storeUrl: 'https://example.test/app');
      await overlay().refreshConfig();
      await overlay().openStore();
      expect(storeOpens, ['https://example.test/app']);
      expect(state().storeOpenFailed, isFalse);
      expect(analytics.events, contains('sys_update_store_opened'));
    });

    test('E4: không mở được cửa hàng thì hiện MSG-47-07', () async {
      storeResult = false;
      api.config = _config(min: '2.0.0', latest: '2.0.0');
      await overlay().refreshConfig();
      await overlay().openStore();
      expect(state().storeOpenFailed, isTrue);
      expect(analytics.events, isNot(contains('sys_update_store_opened')));
    });

    test('Ghi sys_config_fetched, sys_overlay_shown, sys_overlay_action', () async {
      api.config = _config();
      await overlay().refreshConfig();
      overlay()
        ..trackShown(MsgCode.MSG_47_04, '/home')
        ..trackAction(MsgCode.MSG_47_04, 'later');
      expect(analytics.events, ['sys_config_fetched', 'sys_overlay_shown', 'sys_overlay_action']);
    });
  });

  group('SystemBlockInterceptor (BR-10)', () {
    Future<DioException?> send(bool blocked, String path) async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
        ..interceptors.add(SystemBlockInterceptor(isBlocked: () => blocked))
        ..httpClientAdapter = _OkAdapter();
      try {
        await dio.get<dynamic>(path);
        return null;
      } on DioException catch (e) {
        return e;
      }
    }

    test('chặn lệnh khác khi đang bị chặn', () async {
      final e = await send(true, '/app/me/profile');
      expect(e?.type, DioExceptionType.cancel);
    });

    test('vẫn cho gọi cấu hình khi đang bị chặn', () async {
      expect(await send(true, '/public/app-config'), isNull);
    });

    test('không chặn khi bình thường', () async {
      expect(await send(false, '/app/me/profile'), isNull);
    });
  });
}

class _OkAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    '{}',
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}
