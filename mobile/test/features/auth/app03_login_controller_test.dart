import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/auth/data/app_attestation.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_controller.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApi extends Mock implements AuthApi;

class _MockSocialSignIn extends Mock implements SocialSignIn;

class _FakeAttestation implements AppAttestation {
  const _FakeAttestation(this.value);

  final String? value;

  @override
  Future<String?> token() async => value;
}

class _RecordingAnalytics implements AnalyticsTracker {
  final events = <({String name, Map<String, Object?> params})>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) =>
      events.add((name: event, params: params));

  /// Tham số của mọi lần ghi sự kiện [name], theo thứ tự.
  List<Map<String, Object?>> of(String name) => [
    for (final e in events)
      if (e.name == name) e.params,
  ];
}

class _MemoryTokens extends TokenStorage {
  _MemoryTokens() : super(const FlutterSecureStorage());

  String? access;
  String? refresh;

  @override
  Future<void> save({required String access, required String refresh}) async {
    this.access = access;
    this.refresh = refresh;
  }
}

class _MemoryPrefs extends LocalPrefsStorage {
  _MemoryPrefs() : super(const FlutterSecureStorage());

  String? pendingLink;

  @override
  Future<String?> readPendingDeepLink() async => pendingLink;

  @override
  Future<String?> consumePendingDeepLink() async {
    final link = pendingLink;
    pendingLink = null;
    return link;
  }
}

const _device = LoginDevice(
  deviceId: 'device-1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);
const _sessionTokens = SessionTokens(accessToken: 'access-1', refreshToken: 'refresh-1');

LoginResponse _success({
  bool profileCompleted = true,
  bool newAccount = false,
  bool restored = false,
}) => LoginResponse(
  result: LoginResult.success,
  tokens: _sessionTokens,
  profileCompleted: profileCompleted,
  newAccount: newAccount,
  restored: restored,
);

final _purgeAfter = DateTime.utc(2026, 12, 24);

final _consentDocs = [
  ConsentDocument(
    id: 11,
    type: LegalDocumentType.termsPrivacy,
    versionNo: 3,
    effectiveAt: DateTime.utc(2026, 11),
  ),
  ConsentDocument(
    id: 12,
    type: LegalDocumentType.sensitiveData,
    versionNo: 2,
    effectiveAt: DateTime.utc(2026, 11),
  ),
];

AppFailure _server(String msgCode, [Map<String, dynamic> params = const {}]) =>
    AppFailure(kind: FailureKind.server, msgCode: msgCode, params: params);

const _network = AppFailure(kind: FailureKind.network);

/// Chờ mọi microtask đang chạy dở (đọc thiết bị, mã xác thực, gọi API) xong.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

Matcher _navigate(String path, {String? toast}) => isA<LoginNavigate>()
    .having((e) => e.path, 'path', path)
    .having((e) => e.toastMsgCode, 'toastMsgCode', toast);

Matcher _noEffect() => isA<LoginNoEffect>();

Matcher _dialog(String msgCode, {SocialProvider? provider}) => isA<LoginShowDialog>()
    .having((e) => e.msgCode, 'msgCode', msgCode)
    .having((e) => e.provider, 'provider', provider);

void main() {
  late _MockAuthApi api;
  late _MockSocialSignIn social;
  late _MemoryTokens tokens;
  late _MemoryPrefs prefs;
  late _RecordingAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(
      const PasswordLoginRequest(identifier: '', password: '', device: _device),
    );
    registerFallbackValue(
      const SocialLoginRequest(provider: SocialProvider.google, idToken: '', device: _device),
    );
  });

  setUp(() {
    api = _MockAuthApi();
    social = _MockSocialSignIn();
    tokens = _MemoryTokens();
    prefs = _MemoryPrefs();
    analytics = _RecordingAnalytics();
  });

  /// `listen` giữ controller autoDispose sống trong lúc test.
  ProviderContainer createContainer() => ProviderContainer.test(
    retry: noProviderRetry,
    overrides: [
      authApiProvider.overrideWithValue(api),
      loginDeviceProvider.overrideWith((ref) async => _device),
      appAttestationProvider.overrideWithValue(const _FakeAttestation('attest-1')),
      socialSignInProvider.overrideWithValue(social),
      tokenStorageProvider.overrideWithValue(tokens),
      localPrefsStorageProvider.overrideWithValue(prefs),
      analyticsTrackerProvider.overrideWithValue(analytics),
    ],
  )..listen(app03LoginControllerProvider, (_, _) {});

  App03LoginController controllerOf(ProviderContainer c) =>
      c.read(app03LoginControllerProvider.notifier);

  App03LoginState stateOf(ProviderContainer c) => c.read(app03LoginControllerProvider);

  List<PasswordLoginRequest> capturedPassword() =>
      verify(() => api.login(captureAny())).captured.cast<PasswordLoginRequest>();

  List<SocialLoginRequest> capturedSocial() =>
      verify(() => api.socialLogin(captureAny())).captured.cast<SocialLoginRequest>();

  group('APP-03 kiểm tra trên máy (V-01, V-02, E1)', () {
    test('V-01, V-02, E1: trống cả 2 ô thì báo lỗi ở cả 2 ô, không gửi lên máy chủ', () async {
      final c = createContainer();

      final effect = await controllerOf(c).submit('   ', '');

      expect(effect, _noEffect());
      expect(stateOf(c).identifierError, msgBody(MsgCode.MSG_03_01));
      expect(stateOf(c).passwordError, msgBody(MsgCode.MSG_03_02));
      expect(stateOf(c).isSubmitting, isFalse);
      verifyNever(() => api.login(any()));
    });

    test('V-01: chỉ trống ô thứ nhất thì chỉ báo MSG-03-01', () async {
      final c = createContainer();

      await controllerOf(c).submit('', 'Secret@123');

      expect(stateOf(c).identifierError, msgBody(MsgCode.MSG_03_01));
      expect(stateOf(c).passwordError, isNull);
      verifyNever(() => api.login(any()));
    });

    test('V-02: chỉ trống ô mật khẩu thì chỉ báo MSG-03-02', () async {
      final c = createContainer();

      await controllerOf(c).submit('minhanh_hn', '');

      expect(stateOf(c).identifierError, isNull);
      expect(stateOf(c).passwordError, msgBody(MsgCode.MSG_03_02));
      verifyNever(() => api.login(any()));
    });

    test('AC-01, E1 bước 2: gõ vào ô thì ẩn dòng báo lỗi của ô đó', () async {
      final c = createContainer();
      await controllerOf(c).submit('', '');

      controllerOf(c).clearIdentifierError();
      expect(stateOf(c).identifierError, isNull);
      expect(stateOf(c).passwordError, isNotNull);

      controllerOf(c).clearPasswordError();
      expect(stateOf(c).passwordError, isNull);
    });

    test('BR-03, BR-13: bỏ khoảng trắng và đổi chữ thường ô thứ nhất, giữ nguyên mật khẩu, '
        'gửi kèm thiết bị và mã xác thực ứng dụng', () async {
      when(() => api.login(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      await controllerOf(c).submit('  MinhAnh_HN  ', ' Pa ss@1 ');

      final request = capturedPassword().single;
      expect(request.identifier, 'minhanh_hn');
      expect(request.password, ' Pa ss@1 ');
      expect(request.device, _device);
      expect(request.attestationToken, 'attest-1');
      expect(request.restoreAccount, isFalse);
    });
  });

  group('APP-03 đăng nhập thành công (BR-08, BR-09)', () {
    test('AT-02 BR-09: đăng nhập đúng thì lưu phiên trên máy và chuyển APP-07', () async {
      when(() => api.login(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _navigate(Routes.app07Home));
      expect(tokens.access, 'access-1');
      expect(tokens.refresh, 'refresh-1');
      expect(stateOf(c).isSubmitting, isFalse);
      expect(stateOf(c).banner, isNull);
      expect(analytics.of('login_submit'), [
        {'result': 'success', 'method': 'username'},
      ]);
    });

    test('AT-13 (APP-06) BR-01: đăng nhập máy mới, hồ sơ đã xong thì vào thẳng APP-07, không qua APP-05, APP-06', () async {
      when(() => api.login(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _navigate(Routes.app07Home));
    });

    test('BR-08: hồ sơ chưa hoàn tất thì chuyển APP-05 và giữ link đang chờ (A7)', () async {
      prefs.pendingLink = '/missions/42';
      when(() => api.login(any())).thenAnswer((_) async => _success(profileCompleted: false));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _navigate(Routes.app05ProfileSetup));
      expect(prefs.pendingLink, '/missions/42');
    });

    test(
      'BR-08, A7: hồ sơ hoàn tất và có link đang chờ thì mở link, link chỉ dùng 1 lần',
      () async {
        prefs.pendingLink = '/missions/42';
        when(() => api.login(any())).thenAnswer((_) async => _success());
        final c = createContainer();

        final effect = await controllerOf(c).submit('minhanh@gmail.com', 'Secret@123');

        expect(effect, _navigate('/missions/42'));
        expect(prefs.pendingLink, isNull);
        expect(analytics.of('login_submit').single['method'], 'email');
      },
    );

    test('BR-08: link đang chờ rỗng thì về APP-07', () async {
      prefs.pendingLink = '';
      when(() => api.login(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _navigate(Routes.app07Home));
    });

    test('BR-11: đang gửi thì isSubmitting bật, bấm lần nữa không gửi trùng', () async {
      final pending = Completer<LoginResponse>();
      when(() => api.login(any())).thenAnswer((_) => pending.future);
      final c = createContainer();

      final first = controllerOf(c).submit('minhanh_hn', 'Secret@123');
      await _settle();
      expect(stateOf(c).isSubmitting, isTrue);
      expect(stateOf(c).isBusy, isTrue);

      final second = await controllerOf(c).submit('minhanh_hn', 'Secret@123');
      expect(second, _noEffect());

      pending.complete(_success());
      expect(await first, _navigate(Routes.app07Home));
      expect(stateOf(c).isSubmitting, isFalse);
      verify(() => api.login(any())).called(1);
    });

    test('BR-11: bấm 2 lần sát nhau (trước khi đọc xong thiết bị) chỉ gửi 1 yêu cầu', () async {
      when(() => api.login(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      final first = controllerOf(c).submit('minhanh_hn', 'Secret@123');
      final second = controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(await second, _noEffect());
      expect(await first, _navigate(Routes.app07Home));
      verify(() => api.login(any())).called(1);
    });

    test('BR-11: đang gửi thì "Thử lại" không gửi thêm yêu cầu', () async {
      final pending = Completer<LoginResponse>();
      when(() => api.login(any())).thenAnswer((_) => pending.future);
      final c = createContainer();

      final first = controllerOf(c).submit('minhanh_hn', 'Secret@123');
      await _settle();
      expect(await controllerOf(c).retry(), _noEffect());

      pending.complete(_success());
      await first;
      verify(() => api.login(any())).called(1);
    });

    test(
      'E8: máy chủ báo thành công nhưng thiếu token thì banner máy chủ lỗi, không lưu phiên',
      () async {
        when(() => api.login(any())).thenAnswer(
          (_) async => const LoginResponse(result: LoginResult.success, profileCompleted: true),
        );
        final c = createContainer();

        final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

        expect(effect, _noEffect());
        expect(stateOf(c).banner, ErrorBanner.server);
        expect(stateOf(c).isSubmitting, isFalse);
        expect(tokens.access, isNull);
      },
    );

    test('Đăng nhập xong thì quên yêu cầu: "Thử lại" không gửi lại', () async {
      when(() => api.login(any())).thenAnswer((_) async => _success());
      final c = createContainer();
      await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      final effect = await controllerOf(c).retry();

      expect(effect, _noEffect());
      verify(() => api.login(any())).called(1);
    });
  });

  group('APP-03 lỗi đăng nhập bằng mật khẩu', () {
    test('AT-03 E2, BR-04: định danh không tồn tại, sai 3 lần đều chỉ hiện MSG-03-03 dưới ô mật '
        'khẩu, giữ nguyên ô mật khẩu', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_03));
      final c = createContainer();

      for (var i = 0; i < 3; i++) {
        final effect = await controllerOf(c).submit('khongtontai', 'Sai@123');

        expect(effect, _noEffect());
        expect(stateOf(c).passwordError, msgBody(MsgCode.MSG_03_03));
        expect(stateOf(c).identifierError, isNull);
        expect(stateOf(c).isSubmitting, isFalse);
      }
      verify(() => api.login(any())).called(3);
      expect(analytics.of('login_submit').map((p) => p['result']), [
        'wrong_credentials',
        'wrong_credentials',
        'wrong_credentials',
      ]);
    });

    test(
      'E2: từ lần sai thứ 3 hiện MSG-03-05 kèm số lần thử còn lại, giữ nguyên ô mật khẩu',
      () async {
        when(() => api.login(any()))
            .thenThrow(_server(MsgCode.MSG_03_05, {'n': 2, 'số phút khóa': 15}));
        final c = createContainer();

        final effect = await controllerOf(c).submit('minhanh_hn', 'Sai@123');

        expect(effect, _noEffect());
        expect(stateOf(c).passwordError, msgBody(MsgCode.MSG_03_05, {'n': 2, 'số phút khóa': 15}));
        expect(stateOf(c).passwordError, contains('còn 2 lần thử'));
      },
    );

    test('AT-01 E3: sai lần thứ 5 thì popup MSG-03-04 kèm tham số, ghi login_lock; đang khóa nhập '
        'đúng vẫn MSG-03-04 nhưng Google vẫn đăng nhập được', () async {
      const params = {'số lần tối đa': 5, 'số phút': 15};
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_04, params));
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => 'google-id');
      when(() => api.socialLogin(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      final wrong = await controllerOf(c).submit('minhanh_hn', 'Sai@123');
      expect(
        wrong,
        isA<LoginShowDialog>()
            .having((e) => e.msgCode, 'msgCode', MsgCode.MSG_03_04)
            .having((e) => e.params, 'params', params),
      );
      expect(stateOf(c).passwordError, isNull);
      expect(analytics.of('login_submit').single['result'], 'password_locked');
      expect(analytics.of('login_lock'), hasLength(1));

      final correct = await controllerOf(c).submit('minhanh_hn', 'Dung@123');
      expect(correct, _dialog(MsgCode.MSG_03_04));

      final google = await controllerOf(c).signInWith(SocialProvider.google);
      expect(google, _navigate(Routes.app07Home));
    });

    test('E5, V-07: vượt ngưỡng theo thiết bị / IP thì MSG-03-10 dưới ô mật khẩu', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_10, {'số phút': 15}));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Sai@123');

      expect(effect, _noEffect());
      expect(stateOf(c).passwordError, msgBody(MsgCode.MSG_03_10, {'số phút': 15}));
      expect(analytics.of('login_submit').single['result'], 'throttled');
    });

    test('V-01: máy chủ trả MSG-03-01 thì báo dưới ô thứ nhất', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_01));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _noEffect());
      expect(stateOf(c).identifierError, msgBody(MsgCode.MSG_03_01));
      expect(stateOf(c).passwordError, isNull);
    });

    test('V-02: máy chủ trả MSG-03-02 thì báo dưới ô mật khẩu, không xóa ô', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_02));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _noEffect());
      expect(stateOf(c).passwordError, msgBody(MsgCode.MSG_03_02));
    });

    test('AT-05 E9, V-10: thiết bị không đạt xác thực ứng dụng thì popup MSG-03-11, '
        '"Thử lại" không gửi lại', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_11));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _dialog(MsgCode.MSG_03_11));
      expect(analytics.of('login_submit').single['result'], 'device_rejected');
      expect(await controllerOf(c).retry(), _noEffect());
      verify(() => api.login(any())).called(1);
    });

    test('E4, V-06: tài khoản bị khóa do vi phạm thì popup MSG-01-05, quên yêu cầu', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_01_05));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _dialog(MsgCode.MSG_01_05));
      expect(analytics.of('login_submit').single['result'], 'account_locked');
      expect(await controllerOf(c).retry(), _noEffect());
      verify(() => api.login(any())).called(1);
    });

    test('V-09: máy chủ trả MSG-03-07 khi đăng nhập mật khẩu thì popup mặc định Google', () async {
      when(() => api.login(any())).thenThrow(_server(MsgCode.MSG_03_07));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _dialog(MsgCode.MSG_03_07, provider: SocialProvider.google));
    });

    test('E6, V-08: mất mạng thì banner MSG-47-01, giữ nội dung đã nhập', () async {
      when(() => api.login(any())).thenThrow(_network);
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _noEffect());
      expect(stateOf(c).banner, ErrorBanner.network);
      expect(stateOf(c).banner!.msgCode, MsgCode.MSG_47_01);
      expect(stateOf(c).passwordError, isNull);
      expect(stateOf(c).isSubmitting, isFalse);
      expect(analytics.of('login_submit').single, {
        'result': 'network_error',
        'method': 'username',
      });
    });

    test('E8: máy chủ lỗi (mã khác) thì banner MSG-47-08', () async {
      when(() => api.login(any()))
          .thenThrow(const AppFailure(kind: FailureKind.server, statusCode: 500));
      final c = createContainer();

      final effect = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(effect, _noEffect());
      expect(stateOf(c).banner, ErrorBanner.server);
      expect(stateOf(c).banner!.msgCode, MsgCode.MSG_47_08);
      expect(analytics.of('login_submit').single['result'], 'server_error');
    });

    test('E6: "Thử lại" gửi lại đúng yêu cầu trước, thành công thì ẩn banner', () async {
      var calls = 0;
      when(() => api.login(any())).thenAnswer((_) async {
        if (calls++ == 0) throw _network;
        return _success();
      });
      final c = createContainer();
      await controllerOf(c).submit('minhanh_hn', 'Secret@123');
      expect(stateOf(c).banner, ErrorBanner.network);

      final effect = await controllerOf(c).retry();

      expect(effect, _navigate(Routes.app07Home));
      expect(stateOf(c).banner, isNull);
      final requests = capturedPassword();
      expect(requests, hasLength(2));
      expect(requests[1], requests[0]);
    });

    test('Gửi lại thì ẩn lỗi mật khẩu cũ trước khi gọi máy chủ', () async {
      final pending = Completer<LoginResponse>();
      var calls = 0;
      when(() => api.login(any())).thenAnswer((_) {
        if (calls++ == 0) throw _server(MsgCode.MSG_03_03);
        return pending.future;
      });
      final c = createContainer();
      await controllerOf(c).submit('minhanh_hn', 'Sai@123');
      expect(stateOf(c).passwordError, isNotNull);

      final second = controllerOf(c).submit('minhanh_hn', 'Dung@123');
      await _settle();
      expect(stateOf(c).passwordError, isNull);

      pending.complete(_success());
      await second;
    });

    test('"Thử lại" khi chưa có yêu cầu nào thì chỉ ẩn banner, không gọi máy chủ', () async {
      final c = createContainer();

      final effect = await controllerOf(c).retry();

      expect(effect, _noEffect());
      expect(stateOf(c).banner, isNull);
      verifyNever(() => api.login(any()));
      verifyNever(() => api.socialLogin(any()));
    });
  });

  group('APP-03 A8 tài khoản đang chờ xóa', () {
    void stubPendingDeletion() {
      when(() => api.login(any())).thenAnswer((inv) async {
        final request = inv.positionalArguments.first as PasswordLoginRequest;
        return request.restoreAccount
            ? _success(restored: true)
            : LoginResponse(result: LoginResult.pendingDeletion, purgeAfter: _purgeAfter);
      });
    }

    test('AT-04 A8: đúng mật khẩu thì hỏi khôi phục kèm ngày xóa; "Khôi phục tài khoản" thì đăng '
        'nhập và hiện MSG-03-14', () async {
      stubPendingDeletion();
      final c = createContainer();

      final ask = await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      expect(ask, isA<LoginAskRestore>().having((e) => e.purgeAfter, 'purgeAfter', _purgeAfter));
      expect(tokens.access, isNull);
      expect(analytics.of('login_submit').single['result'], 'pending_deletion');

      final effect = await controllerOf(c).answerRestore(restore: true);

      expect(effect, _navigate(Routes.app07Home, toast: MsgCode.MSG_03_14));
      expect(tokens.access, 'access-1');
      expect(analytics.of('account_restore').single['choice'], 'restore');
      // Mục 13: kèm số ngày còn lại tới ngày xóa
      expect(analytics.of('account_restore').single['daysLeft'], isA<int>());
      final requests = capturedPassword();
      expect(requests, hasLength(2));
      expect(requests[1].restoreAccount, isTrue);
      expect(requests[1].identifier, 'minhanh_hn');
      expect(requests[1].password, 'Secret@123');
    });

    test('AT-04 A8 bước 4: "Để sau" thì ở lại APP-03, chưa đăng nhập', () async {
      stubPendingDeletion();
      final c = createContainer();
      await controllerOf(c).submit('minhanh_hn', 'Secret@123');

      final later = await controllerOf(c).answerRestore(restore: false);

      expect(later, _noEffect());
      expect(tokens.access, isNull);
      expect(analytics.of('account_restore').single['choice'], 'later');
      // Đã quên yêu cầu: bấm khôi phục sau đó cũng không gửi lại
      expect(await controllerOf(c).answerRestore(restore: true), _noEffect());
      verify(() => api.login(any())).called(1);
    });

    test('A8, BR-15: tài khoản Google chờ xóa thì khôi phục gửi lại yêu cầu Google', () async {
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => 'google-id');
      when(() => api.socialLogin(any())).thenAnswer((inv) async {
        final request = inv.positionalArguments.first as SocialLoginRequest;
        return request.restoreAccount
            ? _success(restored: true)
            : LoginResponse(result: LoginResult.pendingDeletion, purgeAfter: _purgeAfter);
      });
      final c = createContainer();

      final ask = await controllerOf(c).signInWith(SocialProvider.google);
      expect(ask, isA<LoginAskRestore>());

      final effect = await controllerOf(c).answerRestore(restore: true);

      expect(effect, _navigate(Routes.app07Home, toast: MsgCode.MSG_03_14));
      final requests = capturedSocial();
      expect(requests[1].restoreAccount, isTrue);
      expect(requests[1].idToken, 'google-id');
      verifyNever(() => api.login(any()));
    });
  });

  group('APP-03 A1, A9 đăng nhập Google / Apple', () {
    test('A1: Google thành công thì lưu phiên, chuyển màn hình, ghi login_google', () async {
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => 'google-id');
      when(() => api.socialLogin(any())).thenAnswer((_) async => _success());
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.google);

      expect(effect, _navigate(Routes.app07Home));
      expect(tokens.access, 'access-1');
      expect(stateOf(c).socialInProgress, isNull);
      final request = capturedSocial().single;
      expect(request.provider, SocialProvider.google);
      expect(request.idToken, 'google-id');
      expect(request.device, _device);
      expect(request.attestationToken, 'attest-1');
      expect(analytics.of('login_google'), [
        {'result': 'success', 'newAccount': false},
      ]);
    });

    test('A1 bước 6: đóng hộp chọn tài khoản thì ở lại, không báo lỗi', () async {
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => null);
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.google);

      expect(effect, _noEffect());
      expect(stateOf(c).socialInProgress, isNull);
      expect(stateOf(c).banner, isNull);
      verifyNever(() => api.socialLogin(any()));
      expect(analytics.of('login_google'), [
        {'result': 'cancel'},
      ]);
    });

    test('E7, V-09: Google trả lỗi thì popup MSG-03-07', () async {
      when(() => social.signIn(SocialProvider.google))
          .thenThrow(const SocialSignInException(SocialProvider.google));
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.google);

      expect(effect, _dialog(MsgCode.MSG_03_07, provider: SocialProvider.google));
      expect(stateOf(c).socialInProgress, isNull);
      verifyNever(() => api.socialLogin(any()));
      expect(analytics.of('login_google'), [
        {'result': 'error'},
      ]);
    });

    test('A9 bước 4: Apple trả lỗi thì MSG-03-07 đổi "Google" thành "Apple"', () async {
      when(() => social.signIn(SocialProvider.apple))
          .thenThrow(const SocialSignInException(SocialProvider.apple));
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.apple);

      expect(effect, _dialog(MsgCode.MSG_03_07, provider: SocialProvider.apple));
      expect(analytics.of('login_apple'), [
        {'result': 'error'},
      ]);
    });

    test('A9, E7: máy chủ không xác thực được Apple thì popup MSG-03-07 của Apple', () async {
      when(() => social.signIn(SocialProvider.apple)).thenAnswer((_) async => 'apple-id');
      when(() => api.socialLogin(any())).thenThrow(_server(MsgCode.MSG_03_07));
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.apple);

      expect(effect, _dialog(MsgCode.MSG_03_07, provider: SocialProvider.apple));
      expect(capturedSocial().single.provider, SocialProvider.apple);
      expect(stateOf(c).socialInProgress, isNull);
      expect(analytics.of('login_apple'), [
        {'result': 'error'},
      ]);
    });

    test('A1, E4: tài khoản Google bị khóa do vi phạm thì popup MSG-01-05', () async {
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => 'google-id');
      when(() => api.socialLogin(any())).thenThrow(_server(MsgCode.MSG_01_05));
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.google);

      expect(effect, _dialog(MsgCode.MSG_01_05));
    });

    test('BR-11: đang đăng nhập Google thì khóa nút Đăng nhập, Google, Apple', () async {
      final picking = Completer<String?>();
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) => picking.future);
      final c = createContainer();

      final first = controllerOf(c).signInWith(SocialProvider.google);
      expect(stateOf(c).socialInProgress, SocialProvider.google);
      expect(stateOf(c).isBusy, isTrue);

      expect(await controllerOf(c).submit('minhanh_hn', 'Secret@123'), _noEffect());
      expect(await controllerOf(c).signInWith(SocialProvider.apple), _noEffect());

      picking.complete(null);
      expect(await first, _noEffect());
      verify(() => social.signIn(SocialProvider.google)).called(1);
      verifyNever(() => social.signIn(SocialProvider.apple));
      verifyNever(() => api.login(any()));
    });

    test(
      'E6: mất mạng khi đăng nhập Google thì banner; "Thử lại" gửi lại yêu cầu Google',
      () async {
        when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => 'google-id');
        var calls = 0;
        when(() => api.socialLogin(any())).thenAnswer((_) async {
          if (calls++ == 0) throw _network;
          return _success();
        });
        final c = createContainer();

        final effect = await controllerOf(c).signInWith(SocialProvider.google);
        expect(effect, _noEffect());
        expect(stateOf(c).banner, ErrorBanner.network);
        expect(stateOf(c).socialInProgress, isNull);

        final retried = await controllerOf(c).retry();

        expect(retried, _navigate(Routes.app07Home));
        expect(stateOf(c).banner, isNull);
        verify(() => social.signIn(SocialProvider.google)).called(1);
        final requests = capturedSocial();
        expect(requests, hasLength(2));
        expect(requests[1], requests[0]);
      },
    );

    test('E8: máy chủ lỗi khi đăng nhập Apple thì banner MSG-47-08', () async {
      when(() => social.signIn(SocialProvider.apple)).thenAnswer((_) async => 'apple-id');
      when(() => api.socialLogin(any()))
          .thenThrow(const AppFailure(kind: FailureKind.server, statusCode: 503));
      final c = createContainer();

      final effect = await controllerOf(c).signInWith(SocialProvider.apple);

      expect(effect, _noEffect());
      expect(stateOf(c).banner, ErrorBanner.server);
    });
  });

  group('APP-03 A10 bảng đồng ý điều khoản', () {
    void stubConsent() {
      when(() => social.signIn(SocialProvider.google)).thenAnswer((_) async => 'google-id');
      when(() => api.socialLogin(any())).thenAnswer((inv) async {
        final request = inv.positionalArguments.first as SocialLoginRequest;
        return request.consentDocumentIds == null
            ? LoginResponse(result: LoginResult.consentRequired, consentDocuments: _consentDocs)
            : _success(profileCompleted: false, newAccount: true);
      });
    }

    test('A10, AC-12, BR-10: tài khoản mới qua Google thì hiện bảng đồng ý; đồng ý thì gửi kèm '
        'văn bản đã đồng ý, đăng nhập và chuyển APP-05', () async {
      stubConsent();
      final c = createContainer();

      final ask = await controllerOf(c).signInWith(SocialProvider.google);

      expect(ask, isA<LoginAskConsent>().having((e) => e.documents, 'documents', _consentDocs));
      expect(tokens.access, isNull);
      expect(analytics.of('login_google'), isEmpty);

      final effect = await controllerOf(c).answerConsent(_consentDocs);

      expect(effect, _navigate(Routes.app05ProfileSetup));
      expect(tokens.access, 'access-1');
      final requests = capturedSocial();
      expect(requests, hasLength(2));
      expect(requests[0].consentDocumentIds, isNull);
      expect(requests[1].consentDocumentIds, [11, 12]);
      expect(requests[1].idToken, 'google-id');
      expect(analytics.of('consent_accept'), [
        {'reason': 'new_account', 'versions': 'TERMS_PRIVACY:3,SENSITIVE_DATA:2'},
      ]);
      expect(analytics.of('login_google'), [
        {'result': 'success', 'newAccount': true},
      ]);
    });

    test('A10: đóng bảng đồng ý thì không tạo tài khoản, không gửi lại', () async {
      stubConsent();
      final c = createContainer();
      await controllerOf(c).signInWith(SocialProvider.google);

      final closed = await controllerOf(c).answerConsent(null);

      expect(closed, _noEffect());
      expect(tokens.access, isNull);
      expect(analytics.of('consent_accept'), isEmpty);
      // Đã quên yêu cầu: đồng ý sau đó cũng không gửi
      expect(await controllerOf(c).answerConsent(_consentDocs), _noEffect());
      verify(() => api.socialLogin(any())).called(1);
    });

    test('A10: đồng ý khi không có yêu cầu Google / Apple đang chờ thì không làm gì', () async {
      final c = createContainer();

      final effect = await controllerOf(c).answerConsent(_consentDocs);

      expect(effect, _noEffect());
      verifyNever(() => api.socialLogin(any()));
    });
  });

  group('APP-03 mục 13 sự kiện đo lường', () {
    test('login_view: ghi nguồn mở và có link đang chờ', () async {
      prefs.pendingLink = '/missions/42';
      final c = createContainer();

      await controllerOf(c).trackView(LoginSource.logout);
      prefs.pendingLink = null;
      await controllerOf(c).trackView(LoginSource.launch);

      expect(analytics.of('login_view'), [
        {'source': 'logout', 'hasPendingLink': true},
        {'source': 'launch', 'hasPendingLink': false},
      ]);
    });

    test('AC-05, AC-07: forgot_open ghi nguồn, register_open', () {
      final c = createContainer();

      controllerOf(c)
        ..trackForgotOpen('lock_popup')
        ..trackRegisterOpen();

      expect(analytics.of('forgot_open'), [
        {'source': 'lock_popup'},
      ]);
      expect(analytics.of('register_open'), hasLength(1));
    });
  });

  group('APP-03 mục 13: email ẩn của Apple', () {
    String jwt(Map<String, Object?> payload) {
      String part(Object v) => base64Url.encode(utf8.encode(jsonEncode(v))).replaceAll('=', '');
      return '${part({'alg': 'none'})}.${part(payload)}.sig';
    }

    test('A9: đăng nhập Apple thành công ghi kèm có dùng email ẩn không', () async {
      when(() => social.signIn(SocialProvider.apple))
          .thenAnswer((_) async => jwt({'is_private_email': 'true'}));
      when(() => api.socialLogin(any())).thenAnswer((_) async => _success(newAccount: true));
      final c = createContainer();

      await controllerOf(c).signInWith(SocialProvider.apple);

      expect(analytics.of('login_apple'), [
        {'result': 'success', 'newAccount': true, 'hiddenEmail': true},
      ]);
    });

    test('appleUsesHiddenEmail: đọc claim is_private_email; token không phải JWT thì null', () {
      expect(appleUsesHiddenEmail(jwt({'is_private_email': true})), isTrue);
      expect(appleUsesHiddenEmail(jwt({'is_private_email': 'false'})), isFalse);
      expect(appleUsesHiddenEmail(jwt({'email': 'a@b.vn'})), isNull);
      expect(appleUsesHiddenEmail('dev:dev-apple-user:x@y.vn:Tên'), isNull);
      expect(appleUsesHiddenEmail('a.@@@.c'), isNull);
    });
  });
}
