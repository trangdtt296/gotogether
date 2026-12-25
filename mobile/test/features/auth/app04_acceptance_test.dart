// Tiêu chí nghiệm thu APP-04 Nhập mã OTP trên màn thật, API giả – docs/srs/APP-04.md mục 10.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/screens/app04_otp_screen.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements AuthApi;

const _email = 'minhanh@example.com';
const _device = LoginDevice(
  deviceId: 'd1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);

OtpSent _sent({int resendSeconds = 60, int ttlMinutes = 5}) {
  final now = DateTime.now().toUtc();
  return OtpSent(
    email: _email,
    codeSentAt: now,
    codeExpiresAt: now.add(Duration(minutes: ttlMinutes)),
    resendAvailableAt: now.add(Duration(seconds: resendSeconds)),
  );
}

VerifyOtpResponse _session(OtpFlow flow) => VerifyOtpResponse(
  flow: flow,
  verificationToken: 'verification-token',
  expiresAt: DateTime.utc(2030),
);

void main() {
  late _Api api;
  Object? nextExtra;

  setUpAll(() {
    registerFallbackValue(
      const VerifyOtpRequest(email: _email, flow: OtpFlow.register, code: '000000'),
    );
    registerFallbackValue(
      const ResendOtpRequest(email: _email, flow: OtpFlow.register, device: _device),
    );
  });

  setUp(() {
    api = _Api();
    nextExtra = null;
    when(() => api.resendOtp(any())).thenAnswer((_) async => _sent());
  });

  /// Mở APP-04 từ màn trước của luồng (APP-49 / APP-48).
  Future<ScreenTestApp> open(
    WidgetTester tester, {
    OtpFlow flow = OtpFlow.register,
    OtpSent? sent,
    bool canChangeEmail = true,
  }) async {
    final previous = flow == OtpFlow.register ? Routes.app49Register : Routes.app48ForgotPassword;
    GoRoute next(String path) => GoRoute(
      path: path,
      builder: (_, s) {
        nextExtra = s.extra;
        return Text(path);
      },
    );
    final app = await openScreenApp(
      tester,
      location: previous,
      screens: {
        previous: const SizedBox(),
        Routes.app04Otp: App04OtpScreen(
          args: App04OtpArgs(sent: sent ?? _sent(), flow: flow, canChangeEmail: canChangeEmail),
        ),
      },
      overrides: [
        authApiProvider.overrideWithValue(api),
        loginDeviceProvider.overrideWith((_) async => _device),
      ],
      routes: [next(Routes.app52RegisterCredentials), next(Routes.app50ResetPassword)],
    );
    app.router.push<void>(Routes.app04Otp).ignore();
    await advance(tester);
    return app;
  }

  Finder field() => find.byType(EditableText);
  Finder resend() => find.text('Gửi lại mã');
  Finder countdown() => find.textContaining(RegExp(r'^Gửi lại mã sau \d:\d\d$'));
  String code(WidgetTester tester) => tester.widget<EditableText>(field()).controller.text;
  bool focused(WidgetTester tester) => tester.widget<EditableText>(field()).focusNode.hasFocus;

  Future<void> enter(WidgetTester tester, String text) async {
    await tester.enterText(field(), text);
    await advance(tester);
  }

  /// Bộ nhớ tạm của máy đang có [text].
  void clipboard(WidgetTester tester, String text) {
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': text},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  }

  /// Giữ tay ở 6 ô rồi bấm "Dán" (bản test dùng chữ tiếng Anh của Flutter).
  Future<void> paste(WidgetTester tester) async {
    await tester.longPress(field(), warnIfMissed: false);
    await advance(tester);
    await tapAndAdvance(tester, find.text('Paste').hitTestable());
  }

  void rejectVerify(int status, String msgCode, [Map<String, dynamic>? params]) =>
      when(() => api.verifyOtp(any())).thenAnswer((_) async {
        // Có độ trễ mạng: màn hình kịp vẽ trạng thái đang kiểm tra
        await Future<void>.delayed(const Duration(milliseconds: 200));
        throw problem(status, msgCode, params);
      });

  testWidgets('AT-02 (APP-04): sai quá số lần thì MSG-04-02, "Gửi lại mã" bấm được ngay', (
    tester,
  ) async {
    rejectVerify(410, 'MSG-04-02', {'số lần tối đa': 5});
    await open(tester);

    await enter(tester, '123456');

    expect(find.text(msgBody(MsgCode.MSG_04_02, {'số lần tối đa': 5})), findsOneWidget);
    await tapAndAdvance(tester, resend());
    verify(() => api.resendOtp(any())).called(1);
  });

  testWidgets('AT-03 (APP-04): mã hết hạn thì MSG-04-03, ở lại APP-04', (tester) async {
    rejectVerify(410, 'MSG-04-03');
    final app = await open(tester);

    await enter(tester, '123456');

    expect(find.text(msgBody(MsgCode.MSG_04_03)), findsOneWidget);
    expect(resend(), findsOneWidget);
    expect(app.path, Routes.app04Otp);
  });

  testWidgets('AT-04 (APP-04): luồng đăng ký hiện đủ thành phần, con trỏ sẵn ở ô đầu', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Xác thực email đăng ký'), findsOneWidget);
    expect(find.text('Nhập mã xác nhận'), findsOneWidget);
    expect(find.text(_email), findsOneWidget);
    expect(find.text('Đổi email'), findsOneWidget);
    expect(countdown(), findsOneWidget);
    expect(resend(), findsNothing);
    expect(find.textContaining('Mã có hiệu lực 5 phút.'), findsOneWidget);
    expect(find.byType(GtBackButton), findsOneWidget);
    expect(focused(tester), isTrue);
    expect(tester.widget<EditableText>(field()).keyboardType, TextInputType.number);
  });

  testWidgets('AT-05 (APP-04): luồng đặt lại mật khẩu; đang đăng nhập thì ẩn "Đổi email"', (
    tester,
  ) async {
    await open(tester, flow: OtpFlow.resetPassword, canChangeEmail: false);

    expect(find.text('Đặt lại mật khẩu'), findsOneWidget);
    expect(find.text('Xác thực email đăng ký'), findsNothing);
    expect(find.text('Đổi email'), findsNothing);
  });

  for (final (flow, path) in [
    (OtpFlow.register, Routes.app52RegisterCredentials),
    (OtpFlow.resetPassword, Routes.app50ResetPassword),
  ]) {
    testWidgets('AT-06 (APP-04): đủ 6 số thì tự kiểm tra, mã đúng thì sang $path', (tester) async {
      final pending = Completer<VerifyOtpResponse>();
      when(() => api.verifyOtp(any())).thenAnswer((_) => pending.future);
      final app = await open(tester, flow: flow);

      await enter(tester, '12345');
      verifyNever(() => api.verifyOtp(any()));

      await enter(tester, '123456');
      expect(find.text('Đang kiểm tra mã…'), findsOneWidget);
      expect(tester.widget<GtOtpField>(find.byType(GtOtpField)).enabled, isFalse);
      expect(
        verify(() => api.verifyOtp(captureAny())).captured.single,
        VerifyOtpRequest(email: _email, flow: flow, code: '123456'),
      );

      pending.complete(_session(flow));
      await advance(tester);

      expect(app.path, path);
      final (email, session) = switch (nextExtra) {
        final App52Args a => (a.email, a.session),
        final App50Args a => (a.email, a.session),
        _ => (null, null),
      };
      expect(email, _email);
      expect(session?.verificationToken, 'verification-token');
    });
  }

  testWidgets('AT-07 (APP-04): giữ tay ở 6 ô rồi dán thì tự tách 6 số và tự kiểm tra', (
    tester,
  ) async {
    when(() => api.verifyOtp(any())).thenAnswer((_) async => _session(OtpFlow.register));
    final app = await open(tester);
    clipboard(tester, 'Mã GoTogether: 481-907 (5 phút)');

    await paste(tester);

    final request = verify(() => api.verifyOtp(captureAny())).captured.single as VerifyOtpRequest;
    expect(request.code, '481907');
    expect(app.path, Routes.app52RegisterCredentials);
  });

  testWidgets('AT-07 (APP-04): đang nhập dở hoặc vừa sai mã, dán thì thay cả mã cũ', (
    tester,
  ) async {
    rejectVerify(400, 'MSG-04-01', {'n': 4});
    await open(tester);
    await enter(tester, '12');
    clipboard(tester, '481902');
    await paste(tester);
    clipboard(tester, '481907');
    await paste(tester);

    expect(
      verify(() => api.verifyOtp(captureAny())).captured.map((r) => (r as VerifyOtpRequest).code),
      ['481902', '481907'],
    );
  });

  testWidgets('AT-08 (APP-04): mã sai thì MSG-04-01, bàn phím vẫn bật; gõ lại từ ô đầu', (
    tester,
  ) async {
    rejectVerify(400, 'MSG-04-01', {'n': 4});
    final app = await open(tester);

    await enter(tester, '481902');

    expect(find.text('Mã chưa đúng. Bạn còn 4 lần thử.'), findsOneWidget);
    expect(countdown(), findsNothing);
    expect(app.path, Routes.app04Otp);
    expect(focused(tester), isTrue);

    await enter(tester, '4819027');

    expect(code(tester), '7');
    expect(find.text('Mã chưa đúng. Bạn còn 4 lần thử.'), findsNothing);
    expect(countdown(), findsOneWidget);
  });

  testWidgets('AT-09 (APP-04): hết đếm ngược thì gửi lại được: xóa ô, MSG-04-04, đếm lại', (
    tester,
  ) async {
    await open(tester, sent: _sent(resendSeconds: 0));
    await enter(tester, '123');
    expect(countdown(), findsNothing);

    await tapAndAdvance(tester, resend());

    expect(code(tester), '');
    expect(toasts(), [
      msgBody(MsgCode.MSG_04_04, {'email': _email}),
    ]);
    expect(countdown(), findsOneWidget);
    expect(resend(), findsNothing);
  });

  testWidgets('AT-01 (APP-04): vượt giới hạn gửi mã thì MSG-04-05 kèm số phút dưới 6 ô', (
    tester,
  ) async {
    when(() => api.resendOtp(any())).thenThrow(problem(429, 'MSG-04-05', {'số phút': 12}));
    await open(tester, sent: _sent(resendSeconds: 0));

    await tapAndAdvance(tester, resend());

    expect(find.text(msgBody(MsgCode.MSG_04_05, {'số phút': 12})), findsOneWidget);
    expect(toasts(), isEmpty);
  });

  testWidgets('AT-10 (APP-04): không gửi được email thì MSG-04-09; "Đóng" ở lại', (tester) async {
    when(() => api.resendOtp(any())).thenThrow(problem(503, 'MSG-04-09'));
    final app = await open(tester, sent: _sent(resendSeconds: 0));

    await tapAndAdvance(tester, resend());
    expect(find.text(msgInfo(MsgCode.MSG_04_09).title), findsOneWidget);
    await tapAndAdvance(tester, find.text('Đóng'));

    expect(find.text(msgInfo(MsgCode.MSG_04_09).title), findsNothing);
    expect(app.path, Routes.app04Otp);
    verify(() => api.resendOtp(any())).called(1);
  });

  testWidgets('AT-10 (APP-04): "Thử lại" ở MSG-04-09 thì gửi lại mã', (tester) async {
    var calls = 0;
    when(() => api.resendOtp(any())).thenAnswer((_) async {
      if (++calls == 1) throw problem(503, 'MSG-04-09');
      return _sent();
    });
    await open(tester, sent: _sent(resendSeconds: 0));

    await tapAndAdvance(tester, resend());
    await tapAndAdvance(tester, find.text('Thử lại'));

    expect(calls, 2);
    expect(toasts(), hasLength(1));
  });

  testWidgets('AT-11 (APP-04): tài khoản bị khóa thì MSG-01-05, "Đã hiểu" về APP-03', (
    tester,
  ) async {
    rejectVerify(403, 'MSG-01-05');
    final app = await open(tester, flow: OtpFlow.resetPassword);

    await enter(tester, '123456');
    expect(find.text(msgInfo(MsgCode.MSG_01_05).title), findsOneWidget);
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_01_05).buttonLabels.last));

    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-12 (APP-04): mất mạng thì MSG-47-01, giữ số đã nhập; "Thử lại" kiểm tra lại', (
    tester,
  ) async {
    var calls = 0;
    when(() => api.verifyOtp(any())).thenAnswer((_) async {
      if (++calls == 1) throw offline();
      return _session(OtpFlow.register);
    });
    final app = await open(tester);

    await enter(tester, '123456');

    expect(app.banner, ErrorBanner.network);
    expect(code(tester), '123456');
    expect(app.path, Routes.app04Otp);

    await app.container.read(systemOverlayControllerProvider).retryAction?.call();
    await advance(tester);

    expect(calls, 2);
    expect(app.path, Routes.app52RegisterCredentials);
  });

  for (final (flow, path) in [
    (OtpFlow.register, Routes.app49Register),
    (OtpFlow.resetPassword, Routes.app48ForgotPassword),
  ]) {
    testWidgets('AT-13 (APP-04): "Đổi email", nút quay lại, Back của Android về $path', (
      tester,
    ) async {
      final app = await open(tester, flow: flow);

      for (final leave in <Future<void> Function()>[
        () => tester.tap(find.text('Đổi email')),
        () => tester.tap(find.byType(GtBackButton)),
        () => tester.binding.handlePopRoute(),
      ]) {
        expect(app.path, Routes.app04Otp);
        await leave();
        await advance(tester);
        expect(app.path, path);
        app.router.push<void>(Routes.app04Otp).ignore();
        await advance(tester);
      }
    });
  }

  testWidgets('AT-14 (APP-04): thời hạn, thời gian chờ, số lần hiện theo máy chủ trả', (
    tester,
  ) async {
    rejectVerify(410, 'MSG-04-02', {'số lần tối đa': 3});
    await open(tester, sent: _sent(resendSeconds: 150, ttlMinutes: 10));

    expect(find.textContaining('Mã có hiệu lực 10 phút.'), findsOneWidget);
    expect(find.textContaining('Gửi lại mã sau 2:'), findsOneWidget);
    await enter(tester, '123456');

    expect(find.textContaining('Bạn đã nhập sai 3 lần.'), findsOneWidget);
  });
}
