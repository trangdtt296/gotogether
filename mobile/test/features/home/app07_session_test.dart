// APP-07 AT-01 → AT-07: kiểm tra phiên khi mở app (BR-14, A7, A8, A9).
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/launch/app_launch.dart';
import 'package:gotogether/app/router/app_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/auth_interceptor.dart';
import 'package:gotogether/core/push/push_messaging.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/auth/data/session_api.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/login_notice.dart';
import 'package:gotogether/features/auth/domain/session_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/screens/app07_home_screen.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _ProfileApi extends Mock implements ProfileApi;

class _Request extends Fake implements CompleteProfileRequest;

class _Tokens extends TokenStorage {
  _Tokens() : super(const FlutterSecureStorage());

  String? access = 'access';
  String? refresh = 'refresh';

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
  Future<void> clear() async => access = refresh = null;
}

class _Prefs extends LocalPrefsStorage {
  _Prefs() : super(const FlutterSecureStorage());

  @override
  Future<void> clearHomeCity() async {}
}

class _SessionApi implements SessionApi {
  _SessionApi({this.status, this.failure});

  final SessionStatus? status;
  final DioException? failure;
  int logouts = 0;

  @override
  Future<SessionStatus> getStatus() async {
    if (failure != null) throw failure!;
    return status!;
  }

  @override
  Future<void> reconsent(Map<String, dynamic> body) async {}

  @override
  Future<void> logout() async => logouts++;
}

class _Home implements HomeRepository {
  AppFailure? failure;

  @override
  Future<HomeData> load() async {
    if (failure != null) throw failure!;
    return HomeData(
      displayName: 'Minh Anh',
      city: const HomeCity(id: 1, name: 'Hà Nội'),
      groups: const [],
      maxMembers: 5,
      missions: const [],
      missionAreaStatus: MissionAreaStatus.noSeason,
      missionPoints: const HomeMissionPoints(easy: 1, medium: 2, hard: 3),
      weekPoints: 0,
      serverTime: DateTime.now(),
      unreadNotifications: 0,
    );
  }

  @override
  Future<void> chooseCity(int cityId) async {}

  @override
  Future<HomeCityList> cities({double? latitude, double? longitude}) async =>
      const HomeCityList(cities: []);
}

/// Máy chủ giả trả 401 cho mọi lệnh gọi (phiên đã hết hạn).
class _Unauthorized implements HttpClientAdapter {
  _Unauthorized({this.status = 401, this.code = 'MSG-01-04'});

  final int status;
  final String code;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'code': code}),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

SessionStatus _status({String account = 'ACTIVE', bool profile = true, ConsentUpdate? consent}) =>
    SessionStatus(
      accountStatus: account,
      profileCompleted: profile,
      consentRequired: consent != null,
      consentUpdate: consent,
    );

DioException _error(DioExceptionType type, [int? status]) => DioException(
  requestOptions: RequestOptions(),
  type: type,
  response: status == null ? null : Response(requestOptions: RequestOptions(), statusCode: status),
);

void main() {
  late _Tokens tokens;
  late _Home home;
  late GoRouter router;
  late ProviderContainer container;
  Object? loginExtra;

  setUpAll(() => registerFallbackValue(_Request()));

  setUp(() {
    tokens = _Tokens();
    home = _Home();
    loginExtra = null;
    router = GoRouter(
      initialLocation: Routes.app07Home,
      routes: [
        GoRoute(
          path: Routes.app07Home,
          builder: (_, _) => const Scaffold(body: App07HomeScreen()),
        ),
        GoRoute(
          path: Routes.app03Login,
          builder: (_, state) {
            loginExtra = state.extra;
            return const Text('APP-03');
          },
        ),
        GoRoute(path: Routes.app05ProfileSetup, builder: (_, _) => const Text('APP-05')),
      ],
    );
  });

  /// Khung chờ (skeleton) chạy hiệu ứng liên tục nên không dùng được pumpAndSettle.
  Future<void> advance(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openApp(
    WidgetTester tester,
    SessionApi Function(Ref ref) sessionApi, {
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [
        appEnvProvider.overrideWithValue(
          const AppEnv(
            flavor: AppFlavor.prod,
            apiBaseUrl: 'http://test',
            webBaseUrl: 'http://test',
            googleServerClientId: '',
            googleIosClientId: '',
            appleSignInEnabled: false,
          ),
        ),
        appRouterProvider.overrideWithValue(router),
        tokenStorageProvider.overrideWithValue(tokens),
        localPrefsStorageProvider.overrideWithValue(_Prefs()),
        pushMessagingProvider.overrideWithValue(const DisabledPushMessaging()),
        sessionApiProvider.overrideWith(sessionApi),
        homeRepositoryProvider.overrideWithValue(home),
        ...overrides,
      ],
    );
    // Máy còn phiên nên bootstrap chọn mở thẳng APP-07
    container.read(launchPathProvider.notifier).set(Routes.app07Home);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoTogetherApp()),
    );
    await advance(tester);
  }

  /// Banner ở đầu APP-07 (mục 3 luồng E1, E2).
  Finder banner(ErrorBanner kind) => find.text(kind.msg.body);

  testWidgets('AT-01 (APP-07): phiên hết hạn thì xóa token, về APP-03 kèm toast MSG-01-04', (
    tester,
  ) async {
    await openApp(tester, (ref) {
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = _Unauthorized();
      dio.interceptors.add(
        AuthInterceptor(
          tokens,
          dio,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = _Unauthorized(),
          onSessionExpired: ({required accountLocked}) =>
              ref.read(sessionExpiryProvider.notifier).expired(accountLocked: accountLocked),
        ),
      );
      return SessionApi(dio);
    });

    expect(find.text('APP-03'), findsOneWidget);
    expect((loginExtra! as App03LoginArgs).notice, LoginNotice.sessionExpired);
    expect(tokens.refresh, isNull);
    expect(router.canPop(), isFalse);
  });

  testWidgets('AT-02 (ADM-16): admin khóa khi đang đăng nhập, mở app lần sau hiện MSG-01-05', (
    tester,
  ) async {
    await openApp(tester, (ref) {
      final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = _Unauthorized();
      dio.interceptors.add(
        AuthInterceptor(
          tokens,
          dio,
          refreshDio: Dio(BaseOptions(baseUrl: 'http://test'))
            ..httpClientAdapter = _Unauthorized(status: 403, code: 'MSG-01-05'),
          onSessionExpired: ({required accountLocked}) =>
              ref.read(sessionExpiryProvider.notifier).expired(accountLocked: accountLocked),
        ),
      );
      return SessionApi(dio);
    });

    expect(find.text('APP-03'), findsOneWidget);
    expect((loginExtra! as App03LoginArgs).notice, LoginNotice.accountLocked);
    expect(tokens.refresh, isNull);
    expect(router.canPop(), isFalse);
  });

  testWidgets('AT-02 (APP-07): tài khoản bị khóa thì về APP-03 kèm popup MSG-01-05, xóa token', (
    tester,
  ) async {
    await openApp(tester, (_) => _SessionApi(status: _status(account: 'LOCKED')));

    expect(find.text('APP-03'), findsOneWidget);
    expect((loginExtra! as App03LoginArgs).notice, LoginNotice.accountLocked);
    expect(tokens.refresh, isNull);
    expect(router.canPop(), isFalse);
  });

  testWidgets('AT-03 (APP-07): tài khoản chờ xóa thì về APP-03, không toast', (tester) async {
    await openApp(tester, (_) => _SessionApi(status: _status(account: 'PENDING_DELETION')));

    expect(find.text('APP-03'), findsOneWidget);
    expect(loginExtra, isNull);
    expect(tokens.refresh, isNull);
  });

  testWidgets('AT-04 (APP-07): có điều khoản mới thì hiện MSG-03-13, chỉ đồng ý hoặc đăng xuất', (
    tester,
  ) async {
    final api = _SessionApi(
      status: _status(
        consent: ConsentUpdate(
          documents: [
            ConsentDocument(
              id: 1,
              type: LegalDocumentType.termsPrivacy,
              versionNo: 2,
              effectiveAt: DateTime.utc(2026, 12),
            ),
          ],
          updatedAt: DateTime.utc(2026, 12),
        ),
      ),
    );
    await openApp(tester, (_) => api);
    final title = find.text(msgInfo(MsgCode.MSG_03_13).title);
    expect(title, findsOneWidget);

    // Bấm ra ngoài không đóng được bảng
    await tester.tapAt(const Offset(10, 10));
    await advance(tester);
    expect(title, findsOneWidget);

    await tester.ensureVisible(find.text('Đăng xuất'));
    await tester.tap(find.text('Đăng xuất'));
    await advance(tester);
    expect(find.text('APP-03'), findsOneWidget);
    expect(api.logouts, 1);
    expect(tokens.refresh, isNull);
  });

  testWidgets('AT-05 (APP-07): hồ sơ chưa đủ thì chuyển APP-05, không hiện dữ liệu trang chủ', (
    tester,
  ) async {
    await openApp(tester, (_) => _SessionApi(status: _status(profile: false)));

    expect(find.text('APP-05'), findsOneWidget);
    expect(find.textContaining('Minh Anh'), findsNothing);
    expect(tokens.refresh, isNotNull);
  });

  testWidgets('AT-06 (APP-07): tắt mạng thì ở APP-07 kèm MSG-47-01; có mạng kéo xuống tải được', (
    tester,
  ) async {
    var online = false;
    home.failure = const AppFailure(kind: FailureKind.network);
    await openApp(
      tester,
      (_) => online
          ? _SessionApi(status: _status())
          : _SessionApi(failure: _error(DioExceptionType.connectionError)),
    );

    expect(find.byType(App07HomeScreen), findsOneWidget);
    expect(banner(ErrorBanner.network), findsOneWidget);
    expect(find.textContaining('Minh Anh'), findsNothing);
    expect(tokens.refresh, isNotNull);

    online = true;
    home.failure = null;
    container.invalidate(sessionApiProvider);
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 500), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Minh Anh'), findsWidgets);
    expect(banner(ErrorBanner.network), findsNothing);
  });

  testWidgets('AT-07 (APP-07): máy chủ trả 500 thì ở APP-07 kèm MSG-47-08, không đăng xuất', (
    tester,
  ) async {
    home.failure = const AppFailure(kind: FailureKind.server);
    await openApp(tester, (_) => _SessionApi(failure: _error(DioExceptionType.badResponse, 500)));

    expect(find.byType(App07HomeScreen), findsOneWidget);
    expect(banner(ErrorBanner.server), findsOneWidget);
    expect(tokens.refresh, isNotNull);
  });

  testWidgets(
    'AT-09 (APP-07): mở app khi hồ sơ chưa đủ, lưu hồ sơ xong vào APP-07 không quay lại',
    (tester) async {
      final profileApi = _ProfileApi();
      when(profileApi.getProfile).thenAnswer((_) async => const Profile());
      when(profileApi.listCities).thenAnswer((_) async => const []);
      when(() => profileApi.completeProfile(any())).thenAnswer((_) async => const Profile());
      await openApp(
        tester,
        (_) => _SessionApi(status: _status(profile: false)),
        overrides: [profileApiProvider.overrideWithValue(profileApi)],
      );
      expect(find.text('APP-05'), findsOneWidget);

      final form = container.listen(app05ProfileSetupControllerProvider, (_, _) {});
      addTearDown(form.close);
      final controller = container.read(app05ProfileSetupControllerProvider.notifier);
      await advance(tester);
      controller
        ..setBirthDate(DateTime(1994, 5, 13))
        ..setGender(Gender.female)
        ..setCity(4);
      expect(await controller.submit('Minh Anh'), isA<ProfileSaved>());

      router.go(Routes.app07Home);
      await advance(tester);
      expect(find.byType(App07HomeScreen), findsOneWidget);
      expect(find.text('APP-05'), findsNothing);
    },
  );
}
