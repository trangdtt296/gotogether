import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app49_register_controller.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApi extends Mock implements AuthApi;

class _RecordingAnalytics implements AnalyticsTracker {
  final events = <({String name, Map<String, Object?> params})>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) =>
      events.add((name: event, params: params));

  /// Giá trị `result` của mọi lần ghi `register_submit`, theo thứ tự.
  List<Object?> get submitResults => [
    for (final e in events)
      if (e.name == 'register_submit') e.params['result'],
  ];
}

const _device = LoginDevice(
  deviceId: 'device-1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);
const _email = 'minhanh@gmail.com';

final _sent = OtpSent(
  email: _email,
  codeSentAt: DateTime.utc(2026, 12, 4, 3),
  codeExpiresAt: DateTime.utc(2026, 12, 4, 3, 5),
  resendAvailableAt: DateTime.utc(2026, 12, 4, 3, 1),
);

AppFailure _server(String msgCode, [Map<String, dynamic> params = const {}]) =>
    AppFailure(kind: FailureKind.server, msgCode: msgCode, params: params);

Matcher _noEffect() => isA<RegisterNoEffect>();

Matcher _dialog(String msgCode, {Map<String, dynamic> params = const {}}) =>
    isA<RegisterShowDialog>()
        .having((e) => e.msgCode, 'msgCode', msgCode)
        .having((e) => e.email, 'email', _email)
        .having((e) => e.params, 'params', params);

void main() {
  late _MockAuthApi api;
  late _RecordingAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(
      const RegisterEmailRequest(
        email: '',
        acceptTerms: false,
        acceptSensitiveData: false,
        device: _device,
      ),
    );
  });

  setUp(() {
    api = _MockAuthApi();
    analytics = _RecordingAnalytics();
  });

  /// `listen` giữ controller autoDispose sống trong lúc test.
  ProviderContainer createContainer() => ProviderContainer.test(
    retry: noProviderRetry,
    overrides: [
      authApiProvider.overrideWithValue(api),
      loginDeviceProvider.overrideWith((ref) async => _device),
      analyticsTrackerProvider.overrideWithValue(analytics),
    ],
  )..listen(app49RegisterControllerProvider, (_, _) {});

  App49RegisterController controllerOf(ProviderContainer c) =>
      c.read(app49RegisterControllerProvider.notifier);

  App49RegisterState stateOf(ProviderContainer c) => c.read(app49RegisterControllerProvider);

  /// Container đã tích đủ 2 ô đồng ý.
  ProviderContainer acceptedContainer() {
    final c = createContainer();
    controllerOf(c)
      ..toggleTerms()
      ..toggleSensitiveData();
    return c;
  }

  group('APP-49 ô tích đồng ý (BR-09, V-12, E11)', () {
    test('BR-09: mặc định chưa tích ô nào, chưa có lỗi', () {
      final c = createContainer();

      expect(stateOf(c), const App49RegisterState());
      expect(stateOf(c).acceptTerms, isFalse);
      expect(stateOf(c).acceptSensitiveData, isFalse);
    });

    test('V-12, E11: chưa tích ô nào thì báo MSG-49-12 dưới cả 2 ô, không gửi', () async {
      final c = createContainer();

      final effect = await controllerOf(c).submit(_email);

      expect(effect, _noEffect());
      expect(stateOf(c).termsError, isTrue);
      expect(stateOf(c).sensitiveError, isTrue);
      expect(stateOf(c).emailError, isNull);
      expect(stateOf(c).isSubmitting, isFalse);
      verifyNever(() => api.registerSendEmailCode(any()));
      expect(analytics.submitResults, ['consent_missing']);
    });

    test('AT-03 (APP-49) V-12, E11: chỉ thiếu ô 2 thì chỉ báo dưới ô 2', () async {
      final c = createContainer();
      controllerOf(c).toggleTerms();

      await controllerOf(c).submit(_email);

      expect(stateOf(c).termsError, isFalse);
      expect(stateOf(c).sensitiveError, isTrue);
      verifyNever(() => api.registerSendEmailCode(any()));
    });

    test('AC-04: bấm ô tích thì đổi trạng thái và ẩn MSG-49-12 của riêng ô đó', () async {
      final c = createContainer();
      await controllerOf(c).submit(_email);

      controllerOf(c).toggleTerms();
      expect(stateOf(c).acceptTerms, isTrue);
      expect(stateOf(c).termsError, isFalse);
      expect(stateOf(c).sensitiveError, isTrue);

      controllerOf(c).toggleSensitiveData();
      expect(stateOf(c).acceptSensitiveData, isTrue);
      expect(stateOf(c).sensitiveError, isFalse);

      controllerOf(c)
        ..toggleTerms()
        ..toggleSensitiveData();
      expect(stateOf(c).acceptTerms, isFalse);
      expect(stateOf(c).acceptSensitiveData, isFalse);
    });
  });

  group('APP-49 kiểm tra email trên máy (V-01, V-04)', () {
    test('V-01, E1: ô Email trống thì báo MSG-49-01, không gửi', () async {
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit('   ');

      expect(effect, _noEffect());
      expect(stateOf(c).emailError, msgBody(MsgCode.MSG_49_01));
      expect(stateOf(c).termsError, isFalse);
      expect(stateOf(c).sensitiveError, isFalse);
      verifyNever(() => api.registerSendEmailCode(any()));
      expect(analytics.submitResults, ['validation_error']);
    });

    test('V-04, E4: email sai định dạng thì báo MSG-49-04, không gửi', () async {
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit('minhanh@gmail');

      expect(effect, _noEffect());
      expect(stateOf(c).emailError, msgBody(MsgCode.MSG_49_04));
      verifyNever(() => api.registerSendEmailCode(any()));
    });

    test('V-01, V-12: trống email và chưa tích thì báo cả email lẫn 2 ô tích', () async {
      final c = createContainer();

      await controllerOf(c).submit('');

      expect(stateOf(c).emailError, msgBody(MsgCode.MSG_49_01));
      expect(stateOf(c).termsError, isTrue);
      expect(stateOf(c).sensitiveError, isTrue);
      expect(analytics.submitResults, ['validation_error']);
    });

    test('AC-03, V-04: rời ô Email có nội dung sai định dạng thì báo MSG-49-04', () {
      final c = createContainer();

      controllerOf(c).validateEmailOnBlur('  minhanh@@gmail.com ');

      expect(stateOf(c).emailError, msgBody(MsgCode.MSG_49_04));
    });

    test('AC-03: rời ô Email trống hoặc hợp lệ thì không báo lỗi', () {
      final c = createContainer();

      controllerOf(c)
        ..validateEmailOnBlur('   ')
        ..validateEmailOnBlur(' MinhAnh@Gmail.com ');

      expect(stateOf(c).emailError, isNull);
    });

    test('Mục 6 STT 8: sửa ô Email thì ẩn lỗi email và lỗi giới hạn', () async {
      when(() => api.registerSendEmailCode(any()))
          .thenThrow(_server(MsgCode.MSG_49_09, {'số phút': 10}));
      final c = acceptedContainer();
      await controllerOf(c).submit(_email);
      controllerOf(c).validateEmailOnBlur('sai');
      expect(stateOf(c).limitError, isNotNull);
      expect(stateOf(c).emailError, isNotNull);

      controllerOf(c).clearEmailError();

      expect(stateOf(c).limitError, isNull);
      expect(stateOf(c).emailError, isNull);
    });
  });

  group('APP-49 gửi mã xác nhận', () {
    test(
      'AT-01 (APP-49) BR-03, luồng chính bước 6: gửi email đã chuẩn hóa kèm 2 ô tích và thiết bị, '
      'thành công thì chuyển APP-04',
      () async {
        when(() => api.registerSendEmailCode(any())).thenAnswer((_) async => _sent);
        final c = acceptedContainer();

        final effect = await controllerOf(c).submit('  MinhAnh@Gmail.COM ');

        expect(effect, isA<RegisterGoToOtp>().having((e) => e.sent, 'sent', _sent));
        final request =
            verify(() => api.registerSendEmailCode(captureAny())).captured.single
                as RegisterEmailRequest;
        expect(request.email, _email);
        expect(request.acceptTerms, isTrue);
        expect(request.acceptSensitiveData, isTrue);
        expect(request.device, _device);
        expect(stateOf(c).isSubmitting, isFalse);
        expect(analytics.submitResults, ['success']);
      },
    );

    test('BR-11: đang gửi thì isSubmitting bật, bấm lần nữa không gửi trùng', () async {
      final pending = Completer<OtpSent>();
      when(() => api.registerSendEmailCode(any())).thenAnswer((_) => pending.future);
      final c = acceptedContainer();

      final first = controllerOf(c).submit(_email);
      expect(stateOf(c).isSubmitting, isTrue);

      expect(await controllerOf(c).submit(_email), _noEffect());

      pending.complete(_sent);
      expect(await first, isA<RegisterGoToOtp>());
      expect(stateOf(c).isSubmitting, isFalse);
      verify(() => api.registerSendEmailCode(any())).called(1);
    });

    test('E5, V-06: email đã có tài khoản thì popup MSG-49-06 kèm email đã nhập', () async {
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_06));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(' MinhAnh@gmail.com');

      expect(effect, _dialog(MsgCode.MSG_49_06));
      expect(stateOf(c).isSubmitting, isFalse);
      expect(analytics.submitResults, ['email_exists']);
    });

    test('AT-02 (APP-49): biến thể Gmail của email đã có tài khoản thì MSG-49-06, không sang '
        'APP-04', () async {
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_06));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit('Minh.Anh+go@googlemail.com');

      // Máy chủ quy đổi biến thể Gmail; app chỉ cắt khoảng trắng, đổi chữ thường
      expect(effect, isA<RegisterShowDialog>());
      expect((effect as RegisterShowDialog).msgCode, MsgCode.MSG_49_06);
      final request =
          verify(() => api.registerSendEmailCode(captureAny())).captured.single
              as RegisterEmailRequest;
      expect(request.email, 'minh.anh+go@googlemail.com');
    });

    test('E12, V-13: email đang chờ xóa thì popup MSG-49-13 kèm ngày xóa vĩnh viễn', () async {
      const params = {'ngày xóa vĩnh viễn': '24/12/2026'};
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_13, params));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(_email);

      expect(effect, _dialog(MsgCode.MSG_49_13, params: params));
      expect(analytics.submitResults, ['pending_deletion']);
    });

    test('E9, V-10: không gửi được email thì popup MSG-49-11', () async {
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_11));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(_email);

      expect(effect, _dialog(MsgCode.MSG_49_11));
      expect(analytics.submitResults, ['send_failed']);
    });

    test(
      'E8, V-09: vượt giới hạn gửi mã thì báo MSG-49-09 phía trên nút, gửi lại thì ẩn',
      () async {
        var calls = 0;
        when(() => api.registerSendEmailCode(any())).thenAnswer((_) async {
          if (calls++ == 0) throw _server(MsgCode.MSG_49_09, {'số phút': 10});
          return _sent;
        });
        final c = acceptedContainer();

        final effect = await controllerOf(c).submit(_email);

        expect(effect, _noEffect());
        expect(stateOf(c).limitError, msgBody(MsgCode.MSG_49_09, {'số phút': 10}));
        expect(stateOf(c).emailError, isNull);
        expect(analytics.submitResults, ['rate_limited']);

        final again = await controllerOf(c).submit(_email);

        expect(again, isA<RegisterGoToOtp>());
        expect(stateOf(c).limitError, isNull);
      },
    );

    test('V-04: máy chủ trả MSG-49-04 thì báo dưới ô Email', () async {
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_04));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(_email);

      expect(effect, _noEffect());
      expect(stateOf(c).emailError, msgBody(MsgCode.MSG_49_04));
      expect(analytics.submitResults, ['validation_error']);
    });

    test('V-01: máy chủ trả MSG-49-01 thì báo dưới ô Email', () async {
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_01));
      final c = acceptedContainer();

      await controllerOf(c).submit(_email);

      expect(stateOf(c).emailError, msgBody(MsgCode.MSG_49_01));
    });

    test('V-12, E10: đã tích đủ 2 ô mà máy chủ vẫn trả MSG-49-12 thì banner máy chủ lỗi', () async {
      when(() => api.registerSendEmailCode(any())).thenThrow(_server(MsgCode.MSG_49_12));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(_email);

      // Đã tích đủ 2 ô mà máy chủ vẫn báo thiếu đồng ý: phản hồi bất thường → banner máy chủ lỗi
      expect(effect, _noEffect());
      expect(stateOf(c).banner, ErrorBanner.server);
      expect(stateOf(c).termsError, isFalse);
      expect(stateOf(c).sensitiveError, isFalse);
      expect(analytics.submitResults, ['server_error']);
    });

    test('E10, V-11: mất mạng thì banner MSG-47-01, giữ nguyên ô tích', () async {
      when(() => api.registerSendEmailCode(any()))
          .thenThrow(const AppFailure(kind: FailureKind.network));
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(_email);

      expect(effect, _noEffect());
      expect(stateOf(c).banner, ErrorBanner.network);
      expect(stateOf(c).banner!.msgCode, MsgCode.MSG_47_01);
      expect(stateOf(c).acceptTerms, isTrue);
      expect(stateOf(c).acceptSensitiveData, isTrue);
      expect(stateOf(c).isSubmitting, isFalse);
      expect(analytics.submitResults, ['network_error']);
    });

    test('E10: máy chủ lỗi thì banner MSG-47-08; gửi lại thì ẩn banner', () async {
      var calls = 0;
      when(() => api.registerSendEmailCode(any())).thenAnswer((_) async {
        if (calls++ == 0) throw const AppFailure(kind: FailureKind.server, statusCode: 500);
        return _sent;
      });
      final c = acceptedContainer();

      final effect = await controllerOf(c).submit(_email);

      expect(effect, _noEffect());
      expect(stateOf(c).banner, ErrorBanner.server);
      expect(stateOf(c).banner!.msgCode, MsgCode.MSG_47_08);
      expect(analytics.submitResults, ['server_error']);

      await controllerOf(c).submit(_email);

      expect(stateOf(c).banner, isNull);
    });
  });

  test('Mục 12: register_view ghi nguồn mở', () {
    final c = createContainer();

    controllerOf(c).trackView(RegisterSource.otp);

    expect(analytics.events.single.name, 'register_view');
    expect(analytics.events.single.params, {'source': 'otp'});
  });
}
