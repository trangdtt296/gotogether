import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app04_otp_controller.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApi extends Mock implements AuthApi;

/// Ghi lại sự kiện đo lường để kiểm tra tham số (mục 13).
class _FakeAnalytics implements AnalyticsTracker {
  final events = <(String, Map<String, Object?>)>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) => events.add((event, params));

  /// Tham số của các lần ghi [event], theo thứ tự.
  List<Map<String, Object?>> paramsOf(String event) => [
    for (final (name, params) in events)
      if (name == event) params,
  ];
}

const _email = 'minhanh@example.com';
const _device = LoginDevice(
  deviceId: 'device-1',
  deviceName: 'Pixel 8',
  platform: ClientPlatform.android,
);

/// Giờ máy chủ cố ý lệch xa giờ máy để kiểm tra app chỉ dùng độ lệch.
final _serverSentAt = DateTime.utc(2020, 1, 1, 10);

OtpSent _sent({
  Duration resendIn = const Duration(seconds: 60),
  Duration ttl = const Duration(minutes: 5),
}) => OtpSent(
  email: _email,
  codeSentAt: _serverSentAt,
  codeExpiresAt: _serverSentAt.add(ttl),
  resendAvailableAt: _serverSentAt.add(resendIn),
);

final _session = VerifyOtpResponse(
  flow: OtpFlow.register,
  verificationToken: 'verification-token',
  expiresAt: DateTime.utc(2030),
);

AppFailure _server(String msgCode, [Map<String, dynamic> params = const {}]) =>
    AppFailure(kind: FailureKind.server, msgCode: msgCode, params: params);

const _network = AppFailure(kind: FailureKind.network);

typedef _Ctx = ({ProviderContainer container, App04OtpArgs args});

void main() {
  late _MockAuthApi api;
  late _FakeAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(
      const VerifyOtpRequest(email: _email, flow: OtpFlow.register, code: '000000'),
    );
    registerFallbackValue(
      const ResendOtpRequest(email: _email, flow: OtpFlow.register, device: _device),
    );
  });

  setUp(() {
    api = _MockAuthApi();
    analytics = _FakeAnalytics();
  });

  /// Tạo container và giữ provider autoDispose sống trong lúc test.
  _Ctx create({OtpSent? sent, OtpFlow flow = OtpFlow.register}) {
    final args = App04OtpArgs(sent: sent ?? _sent(), flow: flow);
    final container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [
        authApiProvider.overrideWithValue(api),
        loginDeviceProvider.overrideWith((ref) async => _device),
        analyticsTrackerProvider.overrideWithValue(analytics),
      ],
    )..listen(app04OtpControllerProvider(args), (_, _) {});
    return (container: container, args: args);
  }

  App04OtpController controllerOf(_Ctx c) =>
      c.container.read(app04OtpControllerProvider(c.args).notifier);

  App04OtpState stateOf(_Ctx c) => c.container.read(app04OtpControllerProvider(c.args));

  /// Nhập đủ 6 số rồi kiểm tra (BR-05).
  Future<OtpEffect> enterAndVerify(_Ctx c, [String code = '123456']) {
    final controller = controllerOf(c)..onCodeChanged(code);
    return controller.verify();
  }

  group('Trạng thái ban đầu', () {
    test('BR-02 đếm ngược "Gửi lại mã" và thời hạn mã tính theo độ lệch giờ máy chủ', () {
      final before = DateTime.now();
      final c = create();
      final s = stateOf(c);

      expect(s.email, _email);
      expect(s.code, '');
      expect(s.error, isNull);
      expect(s.resendUnlocked, isFalse);
      // Mốc theo đồng hồ máy, không theo giờ máy chủ (2020)
      expect(s.codeSentAt.isBefore(before), isFalse);
      expect(s.resendAt.difference(s.codeSentAt), const Duration(seconds: 60));
      expect(s.codeTtlMinutes, 5);
    });

    test('BR-11 thời hạn mã và thời gian chờ lấy theo tham số máy chủ trả, không ghi cứng', () {
      final s = stateOf(
        create(
          sent: _sent(resendIn: const Duration(seconds: 90), ttl: const Duration(minutes: 10)),
        ),
      );

      expect(s.resendAt.difference(s.codeSentAt), const Duration(seconds: 90));
      expect(s.codeTtlMinutes, 10);
    });

    test('BR-02 máy chủ trả mốc gửi lại trước lúc gửi mã thì "Gửi lại mã" bấm được ngay', () {
      final s = stateOf(create(sent: _sent(resendIn: const Duration(seconds: -5))));

      expect(s.resendAt, s.codeSentAt);
    });

    test('Mục 13 sự kiện otp_view ghi mục đích và màn hình nguồn theo luồng', () {
      controllerOf(create()).trackView();
      controllerOf(create(flow: OtpFlow.resetPassword)).trackView();

      expect(analytics.paramsOf('otp_view'), [
        {'purpose': 'register', 'source': 'APP-49'},
        {'purpose': 'reset', 'source': 'APP-48'},
      ]);
    });
  });

  group('Nhập mã', () {
    test('V-01 chưa đủ 6 số thì không gửi máy chủ kiểm tra', () async {
      final c = create();

      final effect = await enterAndVerify(c, '12345');

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).code, '12345');
      expect(stateOf(c).isVerifying, isFalse);
      verifyNever(() => api.verifyOtp(any()));
    });

    test('BR-05 đủ 6 số thì gửi máy chủ đúng email, luồng, mã và chuyển màn hình', () async {
      when(() => api.verifyOtp(any())).thenAnswer((_) async => _session);
      final c = create();

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpVerified>().having((e) => e.session, 'session', _session));
      final request = verify(() => api.verifyOtp(captureAny())).captured.single;
      expect(
        request,
        const VerifyOtpRequest(email: _email, flow: OtpFlow.register, code: '123456'),
      );
      expect(stateOf(c).isVerifying, isFalse);
      expect(stateOf(c).lastAction, OtpAction.verify);
      expect(analytics.paramsOf('otp_verify').single, containsPair('result', 'success'));
    });

    test('BR-05 nội dung không đổi thì giữ nguyên state', () {
      final c = create();
      final controller = controllerOf(c)..onCodeChanged('12');
      final before = stateOf(c);

      controller.onCodeChanged('12');

      expect(identical(stateOf(c), before), isTrue);
    });

    test('BR-05 đang chờ máy chủ thì không gửi kiểm tra lần nữa, không gửi lại mã', () async {
      final pending = Completer<VerifyOtpResponse>();
      when(() => api.verifyOtp(any())).thenAnswer((_) => pending.future);
      final c = create();

      final first = enterAndVerify(c);
      expect(stateOf(c).isVerifying, isTrue);
      expect(await controllerOf(c).verify(), isA<OtpNoEffect>());
      expect(await controllerOf(c).resend(), isA<OtpNoEffect>());

      pending.complete(_session);
      expect(await first, isA<OtpVerified>());
      expect(stateOf(c).isVerifying, isFalse);
      verify(() => api.verifyOtp(any())).called(1);
      verifyNever(() => api.resendOtp(any()));
    });
  });

  group('Lỗi khi kiểm tra mã', () {
    test('E1 mã sai: hiện MSG-04-01 kèm số lần thử còn lại, gõ lại thì ẩn lỗi', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_04_01, {'n': 3}));
      final c = create();

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpNoEffect>());
      var s = stateOf(c);
      expect(s.error, 'Mã chưa đúng. Bạn còn 3 lần thử.');
      expect(s.restartOnInput, isTrue);
      expect(s.resendUnlocked, isFalse);
      expect(s.isVerifying, isFalse);
      expect(analytics.paramsOf('otp_verify').single, containsPair('result', 'wrong'));

      controllerOf(c).onCodeChanged('1');

      s = stateOf(c);
      expect(s.code, '1');
      expect(s.error, isNull);
      expect(s.restartOnInput, isFalse);
    });

    test('AT-02 sai lần thứ 5: hiện MSG-04-02, "Gửi lại mã" bấm được ngay', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_04_02, {'số lần tối đa': 5}));
      final c = create();

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).error, 'Bạn đã nhập sai 5 lần. Bấm “Gửi lại mã” để nhận mã mới.');
      expect(stateOf(c).resendUnlocked, isTrue);
      expect(analytics.paramsOf('otp_verify').single, containsPair('result', 'cancelled'));
    });

    test('AT-03 mã hết hạn: hiện MSG-04-03, không chuyển màn hình', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_04_03));
      final c = create();

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).error, 'Mã đã hết hạn. Bấm “Gửi lại mã” để nhận mã mới.');
      expect(stateOf(c).resendUnlocked, isTrue);
      expect(stateOf(c).restartOnInput, isTrue);
      expect(analytics.paramsOf('otp_verify').single, containsPair('result', 'expired'));
    });

    test('V-02 luồng 2 email không còn tài khoản: hiện MSG-48-03 dưới các ô', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_48_03));
      final c = create(flow: OtpFlow.resetPassword);

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).error, 'Email này chưa đăng ký tài khoản GoTogether.');
      expect(stateOf(c).resendUnlocked, isFalse);
      expect(analytics.paramsOf('otp_verify').single, {
        'purpose': 'reset',
        'result': 'wrong',
        'seconds_since_sent': isA<int>(),
      });
    });

    test('E6 tài khoản bị khóa do vi phạm: popup MSG-01-05', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_01_05));
      final c = create(flow: OtpFlow.resetPassword);

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpShowDialog>().having((e) => e.msgCode, 'msgCode', MsgCode.MSG_01_05));
      expect(stateOf(c).error, isNull);
      expect(stateOf(c).banner, isNull);
      expect(analytics.paramsOf('otp_verify').single, containsPair('result', 'locked'));
    });

    test('E8 mất mạng: banner MSG-47-01, giữ nguyên các số đã nhập', () async {
      when(() => api.verifyOtp(any())).thenThrow(_network);
      final c = create();

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).banner, ErrorBanner.network);
      expect(stateOf(c).code, '123456');
      expect(stateOf(c).error, isNull);
      expect(stateOf(c).isVerifying, isFalse);
    });

    test('E8 máy chủ trả mã lỗi khác: banner MSG-47-08', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_04_09));
      final c = create();

      final effect = await enterAndVerify(c);

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).banner, ErrorBanner.server);
      expect(stateOf(c).error, isNull);
    });

    test('E8 lỗi máy chủ không có mã MSG: banner MSG-47-08', () async {
      when(() => api.verifyOtp(any()))
          .thenThrow(const AppFailure(kind: FailureKind.server, statusCode: 500));
      final c = create();

      await enterAndVerify(c);

      expect(stateOf(c).banner, ErrorBanner.server);
    });

    test(
      'E8 bấm "Thử lại" sau lỗi mạng khi kiểm tra thì kiểm tra lại cùng mã, ẩn banner',
      () async {
        when(() => api.verifyOtp(any())).thenThrow(_network);
        final c = create();
        await enterAndVerify(c);
        expect(stateOf(c).banner, ErrorBanner.network);

        when(() => api.verifyOtp(any())).thenAnswer((_) async => _session);
        final effect = await controllerOf(c).retry();

        expect(effect, isA<OtpVerified>());
        expect(stateOf(c).banner, isNull);
        verify(() => api.verifyOtp(any())).called(2);
        verifyNever(() => api.resendOtp(any()));
      },
    );
  });

  group('A1 Gửi lại mã', () {
    test('A1 thành công: xóa các ô, ẩn lỗi, đếm ngược lại theo mã mới, đếm số lần gửi', () async {
      when(() => api.verifyOtp(any())).thenThrow(_server(MsgCode.MSG_04_03));
      when(() => api.resendOtp(any())).thenAnswer(
        (_) async =>
            _sent(resendIn: const Duration(seconds: 120), ttl: const Duration(minutes: 10)),
      );
      final c = create();
      await enterAndVerify(c);
      expect(stateOf(c).resendUnlocked, isTrue);

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpResent>().having((e) => e.email, 'email', _email));
      final s = stateOf(c);
      expect(s.code, '');
      expect(s.error, isNull);
      expect(s.restartOnInput, isFalse);
      expect(s.resendUnlocked, isFalse);
      expect(s.resendCount, 1);
      expect(s.isResending, isFalse);
      expect(s.lastAction, OtpAction.resend);
      expect(s.resendAt.difference(s.codeSentAt), const Duration(seconds: 120));
      expect(s.codeTtlMinutes, 10);
      final request = verify(() => api.resendOtp(captureAny())).captured.single;
      expect(
        request,
        const ResendOtpRequest(email: _email, flow: OtpFlow.register, device: _device),
      );
    });

    test('A1 sự kiện otp_resend ghi lần gửi thứ mấy (lần gửi đầu ở APP-49 là lần 1)', () async {
      when(() => api.resendOtp(any())).thenAnswer((_) async => _sent());
      final c = create();

      await controllerOf(c).resend();
      await controllerOf(c).resend();

      expect(stateOf(c).resendCount, 2);
      expect(analytics.paramsOf('otp_resend'), [
        {'purpose': 'register', 'attempt': 2},
        {'purpose': 'register', 'attempt': 3},
      ]);
    });

    test('A1 bước 2 đang gửi lại mã thì đủ 6 số cũng không kiểm tra mã cũ', () async {
      final pending = Completer<OtpSent>();
      when(() => api.resendOtp(any())).thenAnswer((_) => pending.future);
      final c = create();

      final resending = controllerOf(c).resend();
      controllerOf(c).onCodeChanged('123456');
      expect(await controllerOf(c).verify(), isA<OtpNoEffect>());

      pending.complete(_sent());
      await resending;
      verifyNever(() => api.verifyOtp(any()));
    });

    test('A1 đang gửi lại mã thì bấm lần nữa không gửi thêm', () async {
      final pending = Completer<OtpSent>();
      when(() => api.resendOtp(any())).thenAnswer((_) => pending.future);
      final c = create();

      final first = controllerOf(c).resend();
      expect(stateOf(c).isResending, isTrue);
      expect(await controllerOf(c).resend(), isA<OtpNoEffect>());

      pending.complete(_sent());
      expect(await first, isA<OtpResent>());
      expect(stateOf(c).isResending, isFalse);
      verify(() => api.resendOtp(any())).called(1);
    });

    test('AT-01 vượt giới hạn gửi mã: hiện MSG-04-05 kèm số phút phải chờ', () async {
      when(() => api.resendOtp(any())).thenThrow(_server(MsgCode.MSG_04_05, {'số phút': 12}));
      final c = create();
      controllerOf(c).onCodeChanged('12');

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpNoEffect>());
      final s = stateOf(c);
      expect(s.error, 'Bạn đã yêu cầu mã quá nhiều lần. Thử lại sau 12 phút nhé.');
      expect(s.restartOnInput, isTrue);
      expect(s.resendCount, 0);
      expect(s.code, '12');
      expect(s.isResending, isFalse);
      expect(analytics.paramsOf('otp_resend'), isEmpty);
    });

    test('E7 không gửi được email: popup MSG-04-09', () async {
      when(() => api.resendOtp(any())).thenThrow(_server(MsgCode.MSG_04_09));
      final c = create();

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpShowDialog>().having((e) => e.msgCode, 'msgCode', MsgCode.MSG_04_09));
      expect(stateOf(c).error, isNull);
      expect(stateOf(c).banner, isNull);
    });

    test('E6 gửi lại mã khi tài khoản bị khóa: popup MSG-01-05', () async {
      when(() => api.resendOtp(any())).thenThrow(_server(MsgCode.MSG_01_05));
      final c = create(flow: OtpFlow.resetPassword);

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpShowDialog>().having((e) => e.msgCode, 'msgCode', MsgCode.MSG_01_05));
    });

    test('A1 luồng 2 tài khoản không còn: hiện MSG-48-03 dưới các ô', () async {
      when(() => api.resendOtp(any())).thenThrow(_server(MsgCode.MSG_48_03));
      final c = create(flow: OtpFlow.resetPassword);

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).error, 'Email này chưa đăng ký tài khoản GoTogether.');
    });

    test('E8 mất mạng khi gửi lại mã: banner MSG-47-01', () async {
      when(() => api.resendOtp(any())).thenThrow(_network);
      final c = create();

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).banner, ErrorBanner.network);
      expect(stateOf(c).isResending, isFalse);
      expect(stateOf(c).lastAction, OtpAction.resend);
    });

    test('E8 máy chủ lỗi khi gửi lại mã: banner MSG-47-08', () async {
      when(() => api.resendOtp(any())).thenThrow(_server(MsgCode.MSG_04_01));
      final c = create();

      final effect = await controllerOf(c).resend();

      expect(effect, isA<OtpNoEffect>());
      expect(stateOf(c).banner, ErrorBanner.server);
      expect(stateOf(c).error, isNull);
    });

    test(
      'E8 bấm "Thử lại" sau lỗi mạng khi gửi lại mã thì gửi lại mã, không kiểm tra mã',
      () async {
        when(() => api.resendOtp(any())).thenThrow(_network);
        final c = create();
        controllerOf(c).onCodeChanged('123456');
        await controllerOf(c).resend();

        when(() => api.resendOtp(any())).thenAnswer((_) async => _sent());
        final effect = await controllerOf(c).retry();

        expect(effect, isA<OtpResent>());
        expect(stateOf(c).banner, isNull);
        expect(stateOf(c).code, '');
        verify(() => api.resendOtp(any())).called(2);
        verifyNever(() => api.verifyOtp(any()));
      },
    );
  });

  test('A2 sự kiện otp_change khi bấm "Đổi email" hoặc quay lại', () {
    controllerOf(create(flow: OtpFlow.resetPassword)).trackChange();

    expect(analytics.paramsOf('otp_change'), [
      {'purpose': 'reset'},
    ]);
  });
}
