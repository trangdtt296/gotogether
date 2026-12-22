// APP-47 AT-01 → AT-20: trạng thái hệ thống dùng chung (lỗi mạng, bảo trì, cập nhật).
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/system_block_interceptor.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
import 'package:gotogether/features/system_status/domain/health_status.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:gotogether/features/system_status/presentation/widgets/system_overlay_host.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements SystemStatusApi {
  AppConfig? config;
  bool fail = false;
  final platforms = <String>[];
  int calls = 0;

  @override
  Future<AppConfig> appConfig(String platform) async {
    calls++;
    platforms.add(platform);
    if (fail || config == null) throw DioException(requestOptions: RequestOptions());
    return config!;
  }

  @override
  Future<HealthStatus> health() => throw UnimplementedError();
}

class _Prefs extends LocalPrefsStorage {
  _Prefs() : super(const FlutterSecureStorage());

  ({String version, DateTime dismissedAt})? dismissed;

  @override
  Future<({String version, DateTime dismissedAt})?> readDismissedUpdate() async => dismissed;

  @override
  Future<void> saveDismissedUpdate(String version, DateTime at) async =>
      dismissed = (version: version, dismissedAt: at);
}

class _Analytics implements AnalyticsTracker {
  @override
  void track(String event, [Map<String, Object?> params = const {}]) {}
}

AppConfig _config({
  bool maintenance = false,
  DateTime? endAt,
  String min = '0.1.0',
  String latest = '0.1.0',
  int refresh = 30,
  int resume = 5,
}) => AppConfig(
  maintenance: MaintenanceConfig(enabled: maintenance, endAt: endAt),
  version: VersionConfig(
    minVersion: min,
    latestVersion: latest,
    storeUrl: 'https://store.test/app',
  ),
  configSchedule: ConfigScheduleConfig(refreshMinutes: refresh, resumeMinutes: resume),
);

void main() {
  late _Api api;
  late _Prefs prefs;
  late ProviderContainer container;
  var storeResult = true;
  var version = '1.2.0';
  var platform = ClientPlatform.android;

  setUp(() {
    api = _Api();
    prefs = _Prefs();
    storeResult = true;
    version = '1.2.0';
    platform = ClientPlatform.android;
  });

  ProviderContainer makeContainer() => container = ProviderContainer.test(
    retry: noProviderRetry,
    overrides: [
      systemStatusApiProvider.overrideWithValue(api),
      localPrefsStorageProvider.overrideWithValue(prefs),
      analyticsTrackerProvider.overrideWithValue(_Analytics()),
      clientPlatformProvider.overrideWithValue(platform),
      appVersionProvider.overrideWithValue(version),
      storeLauncherProvider.overrideWithValue((url) async => storeResult),
    ],
  );

  SystemOverlayController overlay() => container.read(systemOverlayControllerProvider.notifier);
  SystemOverlayState state() => container.read(systemOverlayControllerProvider);

  var taps = 0;

  /// Màn hình giả có một nút, đặt trong khung APP-47 như app thật.
  Future<void> openHost(
    WidgetTester tester, {
    String path = '/home',
    Alignment buttonAt = Alignment.center,
  }) async {
    taps = 0;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: GtTheme.light(),
          home: SystemOverlayHost(
            currentPath: path,
            child: Scaffold(
              body: Align(
                alignment: buttonAt,
                child: TextButton(onPressed: () => taps++, child: const Text('Nút của màn hình')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('So sánh phiên bản (BR-07)', () {
    test(
      'AT-01 (APP-47): 1.2.0 nhỏ hơn 1.10.0 thì bắt buộc cập nhật; 1.10.0 so với 1.2.0 thì không',
      () async {
        makeContainer();
        api.config = _config(min: '1.10.0', latest: '1.10.0');
        await overlay().refreshConfig();
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);

        api.config = _config(min: '1.2.0', latest: '1.2.0');
        await overlay().refreshConfig();
        expect(overlay().activeOverlayMsgCode('1.10.0'), isNull);
      },
    );

    test('AT-02 (APP-47): app chỉ so với cấu hình của nền tảng mình', () async {
      platform = ClientPlatform.ios;
      version = '1.5.0';
      makeContainer();
      // Máy chủ trả cấu hình theo nền tảng gửi lên: iOS tối thiểu 1.0.0, Android tối thiểu 2.0.0
      api.config = _config(min: '1.0.0', latest: '1.5.0');
      await overlay().refreshConfig();

      expect(api.platforms.single, ClientPlatform.ios.apiValue);
      expect(overlay().activeOverlayMsgCode('1.5.0'), isNull);
    });
  });

  group('Banner lỗi mạng / máy chủ (BR-02, BR-12, BR-14)', () {
    testWidgets(
      'AT-03 (APP-47): banner MSG-47-01 ở đầu màn hình, không khóa app, "Thử lại" gọi đúng lệnh vừa lỗi',
      (tester) async {
        makeContainer();
        var retries = 0;
        await openHost(tester);

        overlay().showBanner(ErrorBanner.network, onRetry: () async => retries++);
        await tester.pump();

        expect(find.text('Mất kết nối mạng'), findsOneWidget);
        expect(
          find.text('Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé.'),
          findsOneWidget,
        );
        // Không nền tối, màn hình phía dưới vẫn thao tác được
        await tester.tap(find.text('Nút của màn hình'));
        expect(taps, 1);

        await tester.tap(find.text('Thử lại'));
        await tester.pump();
        expect(retries, 1);
        expect(state().banner, isNull);
      },
    );

    testWidgets('AT-03 (APP-47): đóng banner bằng × thì banner ẩn', (tester) async {
      makeContainer();
      await openHost(tester);
      overlay().showBanner(ErrorBanner.network);
      await tester.pump();

      overlay().dismissBanner();
      await tester.pump();

      expect(find.text('Mất kết nối mạng'), findsNothing);
    });

    testWidgets('AT-04 (APP-47): máy chủ lỗi 5xx thì banner MSG-47-08 "Có lỗi xảy ra"', (
      tester,
    ) async {
      makeContainer();
      await openHost(tester);

      overlay().showBanner(
        ErrorBanner.fromError(const AppFailure(kind: FailureKind.server, statusCode: 500)),
      );
      await tester.pump();

      expect(find.text('Có lỗi xảy ra'), findsOneWidget);
      expect(find.text('Hệ thống đang bận. Bạn thử lại sau ít phút nhé.'), findsOneWidget);
      await tester.tap(find.text('Nút của màn hình'));
      expect(taps, 1);
    });
  });

  group('Bảo trì (BR-03, A2, E2)', () {
    testWidgets(
      'AT-05 (APP-47): MSG-47-02 kèm giờ kết thúc, không có nút tắt, bấm ra ngoài hoặc Back không đóng',
      (tester) async {
        makeContainer();
        // 07:00 UTC = 14:00 giờ Việt Nam
        api.config = _config(maintenance: true, endAt: DateTime.utc(2030, 1, 1, 7));
        await openHost(tester);
        await overlay().refreshConfig();
        await tester.pump();

        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
        expect(find.textContaining('14:00 01/01'), findsOneWidget);
        expect(find.text('Thử lại'), findsOneWidget);
        expect(find.text('Để sau'), findsNothing);

        await tester.tapAt(const Offset(5, 300));
        await tester.pump();
        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pump();
        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
      },
    );

    testWidgets(
      'AT-05 (APP-47): cấu hình không có giờ kết thúc thì bỏ câu giờ, không ghi giờ tự đoán',
      (tester) async {
        makeContainer();
        api.config = _config(maintenance: true);
        await openHost(tester);
        await overlay().refreshConfig();
        await tester.pump();

        expect(find.text('Bạn quay lại sau nhé.'), findsOneWidget);
        expect(find.textContaining('Hệ thống sẽ hoạt động lại lúc'), findsNothing);
      },
    );

    testWidgets('AT-06 (APP-47): hết bảo trì, bấm "Thử lại" thì đóng hộp thoại', (tester) async {
      makeContainer();
      api.config = _config(maintenance: true);
      await openHost(tester);
      await overlay().refreshConfig();
      await tester.pump();

      api.config = _config();
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      await tester.pump();

      expect(find.text('GoTogether đang bảo trì'), findsNothing);
    });

    testWidgets(
      'AT-06 (APP-47): bấm "Thử lại" mà vẫn mất mạng thì giữ hộp thoại, hiện MSG-47-06, không có banner mạng',
      (tester) async {
        makeContainer();
        api.config = _config(maintenance: true);
        await openHost(tester);
        await overlay().refreshConfig();
        await tester.pump();

        api.fail = true;
        await tester.tap(find.text('Thử lại'));
        await tester.pump();
        await tester.pump();

        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
        expect(find.text('Vẫn chưa kết nối được. Bạn thử lại sau ít phút nhé.'), findsOneWidget);
        expect(find.text('Mất kết nối mạng'), findsNothing);
      },
    );
  });

  group('Cập nhật (BR-04, BR-05, BR-06, E3, E4)', () {
    for (final (name, config) in [
      ('MSG-47-02 bảo trì', _config(maintenance: true)),
      ('MSG-47-03 bắt buộc cập nhật', _config(min: '2.0.0', latest: '2.0.0')),
    ]) {
      testWidgets(
        'BR-03, BR-04 (APP-47): $name có nền tối phủ kín, không bấm được màn hình phía dưới',
        (tester) async {
          makeContainer();
          api.config = config;
          await openHost(tester, buttonAt: Alignment.bottomCenter);
          await overlay().refreshConfig();
          await tester.pump();

          final scrim = find.byWidgetPredicate(
            (w) => w is ColoredBox && w.color == GtColors.light.surfaceScrim,
          );
          expect(tester.getSize(scrim), tester.view.physicalSize / tester.view.devicePixelRatio);
          await tester.tap(find.text('Nút của màn hình'), warnIfMissed: false);
          await tester.pump();
          expect(taps, 0);
        },
      );
    }

    testWidgets('AC-05 (APP-47): MSG-47-04 bấm ra ngoài hộp thoại thì đóng', (tester) async {
      makeContainer();
      api.config = _config(latest: '2.0.0');
      await openHost(tester);
      await overlay().refreshConfig();
      await tester.pump();
      expect(find.text('Có phiên bản mới'), findsOneWidget);

      await tester.tapAt(const Offset(5, 300));
      await tester.pumpAndSettle();
      expect(find.text('Có phiên bản mới'), findsNothing);
    });

    testWidgets('AT-07 (APP-47): bắt buộc cập nhật chỉ có nút "Cập nhật", không đóng được', (
      tester,
    ) async {
      makeContainer();
      api.config = _config(min: '2.0.0', latest: '2.0.0');
      await openHost(tester);
      await overlay().refreshConfig();
      await tester.pump();

      expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
      expect(find.text('Cập nhật'), findsOneWidget);
      expect(find.text('Để sau'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    });

    test(
      'AT-07 (APP-47): tắt app rồi mở lại thì hộp thoại hiện lại vì phiên bản vẫn chưa đạt (E3)',
      () async {
        makeContainer();
        api.config = _config(min: '2.0.0', latest: '2.0.0');
        await overlay().refreshConfig();
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);

        // Lần mở app sau: trạng thái mới hoàn toàn, gọi cấu hình lại
        makeContainer();
        expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);
        await overlay().refreshConfig();
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);
      },
    );

    testWidgets(
      'AT-08 (APP-47): không mở được cửa hàng thì hiện MSG-47-07, MSG-47-03 vẫn còn (E4)',
      (tester) async {
        makeContainer();
        storeResult = false;
        api.config = _config(min: '2.0.0', latest: '2.0.0');
        await openHost(tester);
        await overlay().refreshConfig();
        await tester.pump();

        await tester.tap(find.text('Cập nhật'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Không mở được cửa hàng ứng dụng'), findsOneWidget);
        expect(find.text('Đã hiểu'), findsOneWidget);
        await tester.tap(find.text('Đã hiểu'));
        await tester.pump();
        expect(find.text('Không mở được cửa hàng ứng dụng'), findsNothing);
        expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
      },
    );

    testWidgets(
      'AT-09 (APP-47): gợi ý cập nhật đóng được; "Để sau" thì không hiện lại 7 ngày cho cùng phiên bản, bản mới hơn thì hiện lại',
      (tester) async {
        makeContainer();
        api.config = _config(latest: '1.5.0');
        await openHost(tester);
        await overlay().refreshConfig();
        await tester.pump();
        expect(find.text('Có phiên bản mới'), findsOneWidget);

        await tester.tap(find.text('Để sau'));
        await tester.pump();
        expect(find.text('Có phiên bản mới'), findsNothing);

        await overlay().refreshConfig();
        await tester.pump();
        expect(find.text('Có phiên bản mới'), findsNothing);

        api.config = _config(latest: '1.6.0');
        await overlay().refreshConfig();
        await tester.pump();
        expect(find.text('Có phiên bản mới'), findsOneWidget);
      },
    );
  });

  group('Thứ tự ưu tiên (BR-01)', () {
    testWidgets(
      'AT-10 (APP-47): bảo trì, bắt buộc cập nhật, mất mạng cùng đúng thì chỉ hiện bảo trì, không chồng thông báo',
      (tester) async {
        makeContainer();
        api.config = _config(maintenance: true, min: '2.0.0', latest: '2.5.0');
        await openHost(tester);
        await overlay().refreshConfig();
        overlay().showBanner(ErrorBanner.network);
        await tester.pump();

        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
        expect(find.text('Cần cập nhật ứng dụng'), findsNothing);
        expect(find.text('Mất kết nối mạng'), findsNothing);
        expect(find.text('Có phiên bản mới'), findsNothing);

        // Hết bảo trì thì tới bắt buộc cập nhật, rồi tới banner mạng, cuối cùng là gợi ý
        api.config = _config(min: '2.0.0', latest: '2.5.0');
        await overlay().refreshConfig();
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);
        api.config = _config(latest: '2.5.0');
        await overlay().refreshConfig();
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_01);
        overlay().dismissBanner();
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_04);
      },
    );
  });

  group('Đang làm nhiệm vụ (BR-05, BR-10)', () {
    for (final path in [
      '/missions/5/checkin',
      '/missions/5/capture',
      '/missions/5/review',
      '/missions/5/done',
    ]) {
      test('AT-11 (APP-47): ở $path thì không hiện gợi ý MSG-47-04; rời luồng thì hiện', () async {
        makeContainer();
        api.config = _config(latest: '2.0.0');
        await overlay().refreshConfig();
        overlay().setCurrentPath(path);
        expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);

        overlay().setCurrentPath('/home');
        expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_04);
      });
    }

    test('AT-12 (APP-47): bắt buộc cập nhật hoãn ở APP-17 đến APP-19, hiện ngay ở APP-20 hoặc khi thoát', () async {
      makeContainer();
      api.config = _config(min: '2.0.0', latest: '2.0.0');
      await overlay().refreshConfig();

      for (final path in ['/missions/5/checkin', '/missions/5/capture', '/missions/5/review']) {
        overlay().setCurrentPath(path);
        expect(overlay().activeOverlayMsgCode('1.2.0'), isNull, reason: path);
        // BR-10: chưa chặn lệnh gọi, để lượt làm vẫn nộp được
        expect(overlay().blocksApiCalls, isFalse, reason: path);
      }
      overlay().setCurrentPath('/missions/5/done');
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);
      expect(overlay().blocksApiCalls, isTrue);

      overlay().setCurrentPath('/missions/5/review');
      expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);
      overlay().setCurrentPath('/home');
      expect(overlay().activeOverlayMsgCode('1.2.0'), MsgCode.MSG_47_03);
    });

    testWidgets('AT-12 (APP-47): đang ở APP-19 thì không thấy hộp thoại, sang APP-20 thì hiện', (
      tester,
    ) async {
      makeContainer();
      api.config = _config(min: '2.0.0', latest: '2.0.0');
      await openHost(tester, path: '/missions/5/review');
      await overlay().refreshConfig();
      await tester.pump();
      expect(find.text('Cần cập nhật ứng dụng'), findsNothing);

      await openHost(tester, path: '/missions/5/done');
      await tester.pump();
      expect(find.text('Cần cập nhật ứng dụng'), findsOneWidget);
    });

    testWidgets(
      'AT-13 (APP-47): bảo trì giữa lượt làm thì hiện ngay, lượt bị hủy, hết bảo trì đưa về APP-17 để check-in lại',
      (tester) async {
        makeContainer();
        final router = GoRouter(
          initialLocation: '/missions/5/checkin?groupId=7',
          routes: [
            ShellRoute(
              builder: (context, state, child) => SystemOverlayHost(
                currentPath: state.uri.path,
                missionGroupId: int.tryParse(state.uri.queryParameters['groupId'] ?? ''),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/missions/:id/checkin',
                  builder: (_, _) => const Text('Màn check-in'),
                ),
                GoRoute(path: '/missions/:id', builder: (_, _) => const Text('Màn nhiệm vụ')),
              ],
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(theme: GtTheme.light(), routerConfig: router),
          ),
        );
        await tester.pump();

        api.config = _config(maintenance: true);
        await overlay().refreshConfig();
        await tester.pump();
        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
        expect(state().voidedMissionId, 5);
        // Không nộp được gì trong lúc bảo trì (BR-10)
        expect(overlay().blocksApiCalls, isTrue);

        api.config = _config();
        await overlay().refreshConfig();
        await tester.pumpAndSettle();
        expect(find.text('GoTogether đang bảo trì'), findsNothing);
        expect(find.text('Màn check-in'), findsOneWidget);
        expect(state().voidedMissionId, isNull);
      },
    );

    test('AT-13 (APP-47): bảo trì ở ngoài luồng làm nhiệm vụ thì không hủy lượt nào', () async {
      makeContainer();
      overlay().setCurrentPath('/home');
      api.config = _config(maintenance: true);
      await overlay().refreshConfig();
      expect(state().voidedMissionId, isNull);

      // Rời luồng lúc đang bảo trì thì không còn lượt cần làm lại
      makeContainer();
      overlay().setCurrentPath('/missions/5/review');
      await overlay().refreshConfig();
      overlay().setCurrentPath('/home');
      expect(state().voidedMissionId, isNull);
    });

    test(
      'AT-17 (APP-47): đang bảo trì hoặc bắt buộc cập nhật thì app dừng mọi lệnh gọi máy chủ khác',
      () async {
        makeContainer();
        expect(overlay().blocksApiCalls, isFalse);
        api.config = _config(maintenance: true);
        await overlay().refreshConfig();
        expect(overlay().blocksApiCalls, isTrue);

        Future<DioException?> send(String path) async {
          final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
            ..interceptors.add(SystemBlockInterceptor(isBlocked: () => overlay().blocksApiCalls))
            ..httpClientAdapter = _OkAdapter();
          try {
            await dio.get<dynamic>(path);
            return null;
          } on DioException catch (e) {
            return e;
          }
        }

        expect((await send('/app/me/profile'))?.type, DioExceptionType.cancel);
        expect(await send('/public/app-config'), isNull);

        api.config = _config(min: '2.0.0');
        await overlay().refreshConfig();
        expect(overlay().blocksApiCalls, isTrue);
        api.config = _config();
        await overlay().refreshConfig();
        expect(overlay().blocksApiCalls, isFalse);
      },
    );
  });

  group('Lịch gọi cấu hình (BR-08, E1)', () {
    testWidgets(
      'AT-14 (APP-47): về từ nền quá ngưỡng thì gọi lại cấu hình, chưa quá ngưỡng thì không',
      (tester) async {
        makeContainer();
        api.config = _config();
        await overlay().refreshConfig();
        overlay()
          ..onAppPaused()
          ..onAppResumed();
        await tester.pump();
        expect(api.calls, 1, reason: 'về lại trong 5 phút thì không gọi');

        // Ngưỡng do admin chỉnh ở ADM-22: 0 phút thì lần nào cũng quá ngưỡng
        api.config = _config(resume: 0);
        await overlay().refreshConfig();
        overlay().onAppPaused();
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        overlay().onAppResumed();
        await tester.pump();
        expect(api.calls, 3);
      },
    );

    testWidgets('AT-14 (APP-47): đang mở thì gọi lại cấu hình theo chu kỳ admin đặt', (
      tester,
    ) async {
      makeContainer();
      api.config = _config();
      await overlay().refreshConfig();
      expect(api.calls, 1);

      await tester.pump(const Duration(minutes: 29));
      expect(api.calls, 1);
      await tester.pump(const Duration(minutes: 2));
      expect(api.calls, 2);
    });

    testWidgets(
      'AT-15 (APP-47): gọi cấu hình thất bại thì không hiện gì, thử lại ở lần kiểm tra kế tiếp',
      (tester) async {
        makeContainer();
        api.fail = true;
        await openHost(tester);
        await overlay().refreshConfig();
        await tester.pump();

        expect(find.text('Mất kết nối mạng'), findsNothing);
        expect(find.text('Có lỗi xảy ra'), findsNothing);
        expect(overlay().activeOverlayMsgCode('1.2.0'), isNull);

        api
          ..fail = false
          ..config = _config(maintenance: true);
        await tester.pump(const Duration(minutes: 31));
        await tester.pump();
        expect(api.calls, greaterThanOrEqualTo(2));
        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
      },
    );
  });

  group('Phạm vi áp dụng (BR-09, BR-11, BR-12, BR-13)', () {
    testWidgets(
      'AT-16 (APP-47): chưa đăng nhập (APP-02, APP-03) vẫn bị chặn bởi bảo trì hoặc bắt buộc cập nhật',
      (tester) async {
        makeContainer();
        api.config = _config(maintenance: true);
        // Khung APP-47 bọc ngoài mọi màn hình, không cần phiên đăng nhập
        await openHost(tester, path: '/welcome');
        await overlay().refreshConfig();
        await tester.pump();

        expect(find.text('GoTogether đang bảo trì'), findsOneWidget);
      },
    );

    test(
      'AT-18 (APP-47): không hiện thông báo trên màn khởi động của hệ thống',
      () {},
      skip: 'Chưa có cách kiểm tự động: màn khởi động là của hệ điều hành, app chỉ gọi cấu hình sau khi rời APP-01 (bootstrap.dart). Kiểm tay trên máy.',
    );

    test(
      'AT-19 (APP-47): mất mạng thì không hiện nội dung cũ, chỉ có banner và trạng thái rỗng',
      () {
        // Danh sách của màn hình không lưu trên máy: lỗi thì không còn dữ liệu của lần trước
        const failure = AppFailure(kind: FailureKind.network);
        expect(ErrorBanner.fromError(failure), ErrorBanner.network);
        // Các test AT-06 (APP-46), AT-10 (APP-08) kiểm danh sách rỗng khi lỗi mạng
      },
    );

    test('AT-20 (APP-47): lỗi mạng của mọi màn dùng chung banner và nội dung MSG-47-01', () {
      expect(
        ErrorBanner.fromError(const AppFailure(kind: FailureKind.network)),
        ErrorBanner.network,
      );
      expect(ErrorBanner.network.msg.title, 'Mất kết nối mạng');
      expect(
        ErrorBanner.network.msg.body,
        'Bạn kiểm tra Wi-Fi hoặc dữ liệu di động rồi thử lại nhé.',
      );
      expect(ErrorBanner.fromError(const AppFailure(kind: FailureKind.server)), ErrorBanner.server);
      expect(msgBody(MsgCode.MSG_47_08), 'Hệ thống đang bận. Bạn thử lại sau ít phút nhé.');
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
