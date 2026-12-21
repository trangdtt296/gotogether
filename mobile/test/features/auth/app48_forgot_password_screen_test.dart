import 'dart:async';

import 'package:flutter/widgets.dart';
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
import 'package:gotogether/features/auth/domain/password_reset_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/screens/app48_forgot_password_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements AuthApi;

class _FakeRequest extends Fake implements ForgotPasswordRequest;

const _device = LoginDevice(
  deviceId: 'd1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);

OtpSent _sent(String email) {
  final now = DateTime.now().toUtc();
  return OtpSent(
    email: email,
    codeSentAt: now,
    codeExpiresAt: now.add(const Duration(minutes: 5)),
    resendAvailableAt: now.add(const Duration(seconds: 60)),
  );
}

void main() {
  late _Api api;
  Object? otpExtra;

  setUpAll(() => registerFallbackValue(_FakeRequest()));

  setUp(() {
    api = _Api();
    otpExtra = null;
    when(() => api.forgotPassword(any())).thenAnswer((i) async {
      final r = i.positionalArguments.first as ForgotPasswordRequest;
      return _sent(r.email);
    });
  });

  Future<ScreenTestApp> open(
    WidgetTester tester, {
    App48Args args = const App48Args(),
    bool canPop = true,
  }) async {
    final app = await openScreenApp(
      tester,
      location: canPop ? '/start' : Routes.app48ForgotPassword,
      screens: {
        Routes.app48ForgotPassword: App48ForgotPasswordScreen(args: args),
        '/start': const SizedBox(),
        '/settings/change-password': const Text('APP-51'),
      },
      overrides: [
        authApiProvider.overrideWithValue(api),
        loginDeviceProvider.overrideWith((_) async => _device),
      ],
      routes: [
        GoRoute(
          path: Routes.app04Otp,
          builder: (_, s) {
            otpExtra = s.extra;
            return const Text('APP-04');
          },
        ),
      ],
    );
    if (canPop) {
      app.router.push<void>(Routes.app48ForgotPassword).ignore();
      await advance(tester);
    }
    return app;
  }

  Finder email() => find.byType(EditableText);
  Finder send() => find.widgetWithText(GtButton, 'Gửi mã xác nhận');

  Future<void> sendWith(WidgetTester tester, String text) async {
    await tester.enterText(email(), text);
    await advance(tester);
    await tapAndAdvance(tester, send());
  }

  ForgotPasswordRequest sentRequest() =>
      verify(() => api.forgotPassword(captureAny())).captured.last as ForgotPasswordRequest;

  testWidgets('AT-01 (APP-48): mở từ "Quên mật khẩu?" thấy đủ thành phần', (tester) async {
    await open(tester);

    expect(find.text('Quên mật khẩu?'), findsOneWidget);
    expect(
      find.text(
        'Nhập email đã đăng ký. GoTogether sẽ gửi mã xác nhận 6 số để bạn đặt mật khẩu mới.',
      ),
      findsOneWidget,
    );
    expect(find.text('Email đã đăng ký'), findsOneWidget);
    expect(send(), findsOneWidget);
    expect(find.text('Quay lại đăng nhập'), findsOneWidget);
    expect(find.byType(GtBackButton), findsOneWidget);
  });

  testWidgets('AT-02 (APP-48): email mang theo được điền sẵn và sửa được', (tester) async {
    await open(tester, args: const App48Args(email: 'minhanh@example.com'));

    expect(find.text('minhanh@example.com'), findsOneWidget);
    await tester.enterText(email(), 'khac@example.com');
    await advance(tester);
    expect(find.text('khac@example.com'), findsOneWidget);
  });

  testWidgets('AT-03 (APP-48): ô trống thì MSG-48-01 dưới ô, không gọi máy chủ', (tester) async {
    await open(tester);

    await tapAndAdvance(tester, send());

    expect(find.text(msgBody(MsgCode.MSG_48_01)), findsOneWidget);
    verifyNever(() => api.forgotPassword(any()));
  });

  testWidgets('AT-04 (APP-48): email sai định dạng thì MSG-48-02 dưới ô', (tester) async {
    await open(tester);

    await sendWith(tester, 'khong-phai-email');

    expect(find.text(msgBody(MsgCode.MSG_48_02)), findsOneWidget);
    verifyNever(() => api.forgotPassword(any()));
  });

  testWidgets('AT-05 (APP-48): gõ vào ô Email thì dòng lỗi ẩn', (tester) async {
    await open(tester);
    await tapAndAdvance(tester, send());
    expect(find.text(msgBody(MsgCode.MSG_48_01)), findsOneWidget);

    await tester.enterText(email(), 'a');
    await advance(tester);

    expect(find.text(msgBody(MsgCode.MSG_48_01)), findsNothing);
  });

  testWidgets('AT-06 (APP-48): gửi mã thành công thì sang APP-04 luồng 2 mang theo email', (
    tester,
  ) async {
    final app = await open(tester);

    await sendWith(tester, 'minhanh@example.com');

    expect(sentRequest().email, 'minhanh@example.com');
    expect(app.path, Routes.app04Otp);
    final extra = otpExtra;
    expect(extra, isA<App04OtpArgs>().having((a) => a.flow, 'flow', OtpFlow.resetPassword));
    expect((extra! as App04OtpArgs).sent.email, 'minhanh@example.com');
  });

  testWidgets(
    'AT-07 (APP-48): email hoa thường, có khoảng trắng thì app gửi dạng đã cắt khoảng trắng, chữ thường',
    (tester) async {
      await open(tester);

      await sendWith(tester, '  MinhAnh@Example.COM  ');

      expect(sentRequest().email, 'minhanh@example.com');
    },
  );

  testWidgets('AT-08 (APP-48): email chưa đăng ký thì MSG-48-03 dưới ô', (tester) async {
    when(() => api.forgotPassword(any())).thenThrow(problem(404, 'MSG-48-03'));
    await open(tester);

    await sendWith(tester, 'la@example.com');

    expect(find.text(msgBody(MsgCode.MSG_48_03)), findsOneWidget);
  });

  testWidgets('AT-09 (APP-48): vượt giới hạn gửi mã thì MSG-48-04 kèm số phút dưới ô', (
    tester,
  ) async {
    when(() => api.forgotPassword(any())).thenThrow(problem(429, 'MSG-48-04', {'số phút': 7}));
    await open(tester);

    await sendWith(tester, 'minhanh@example.com');

    expect(find.textContaining('7'), findsWidgets);
    expect(find.textContaining('phút'), findsWidgets);
  });

  testWidgets('AT-11 (APP-48): tài khoản bị khóa thì popup MSG-01-05, ở lại APP-48', (
    tester,
  ) async {
    when(() => api.forgotPassword(any())).thenThrow(problem(403, 'MSG-01-05'));
    final app = await open(tester);

    await sendWith(tester, 'minhanh@example.com');

    expect(find.text(msgInfo(MsgCode.MSG_01_05).title), findsOneWidget);
    expect(app.path, Routes.app48ForgotPassword);
  });

  testWidgets(
    'AT-14 (APP-48): dịch vụ email lỗi thì popup MSG-48-07; "Đóng" giữ nội dung đã nhập',
    (tester) async {
      when(() => api.forgotPassword(any())).thenThrow(problem(503, 'MSG-48-07'));
      final app = await open(tester);

      await sendWith(tester, 'minhanh@example.com');
      expect(find.text(msgInfo(MsgCode.MSG_48_07).title), findsOneWidget);
      await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_48_07).buttonLabels.first));

      expect(find.text('minhanh@example.com'), findsOneWidget);
      expect(app.path, Routes.app48ForgotPassword);
    },
  );

  testWidgets('AT-14 (APP-48): "Thử lại" gửi lại yêu cầu', (tester) async {
    var calls = 0;
    when(() => api.forgotPassword(any())).thenAnswer((i) async {
      if (++calls == 1) throw problem(503, 'MSG-48-07');
      return _sent('minhanh@example.com');
    });
    final app = await open(tester);

    await sendWith(tester, 'minhanh@example.com');
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_48_07).buttonLabels.last));

    expect(calls, 2);
    expect(app.path, Routes.app04Otp);
  });

  testWidgets('AT-15 (APP-48): đang xử lý thì nút khóa, không gửi trùng', (tester) async {
    final pending = Completer<OtpSent>();
    when(() => api.forgotPassword(any())).thenAnswer((_) => pending.future);
    await open(tester);

    await tester.enterText(email(), 'minhanh@example.com');
    await advance(tester);
    await tester.tap(send());
    await tester.pump();
    await tester.tap(
      find.byWidgetPredicate((w) => w is GtButton && w.isLoading),
      warnIfMissed: false,
    );
    await tester.pump();

    verify(() => api.forgotPassword(any())).called(1);
    pending.complete(_sent('minhanh@example.com'));
    await advance(tester);
  });

  testWidgets('AT-16 (APP-48): mất mạng thì banner MSG-47-01, giữ nguyên email', (tester) async {
    when(() => api.forgotPassword(any())).thenThrow(offline());
    final app = await open(tester);

    await sendWith(tester, 'minhanh@example.com');

    expect(app.banner, ErrorBanner.network);
    expect(find.text('minhanh@example.com'), findsOneWidget);
  });

  testWidgets('AT-17 (APP-48): máy chủ lỗi thì banner MSG-47-08, giữ nguyên email', (tester) async {
    when(() => api.forgotPassword(any())).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    await sendWith(tester, 'minhanh@example.com');

    expect(app.banner, ErrorBanner.server);
    expect(find.text('minhanh@example.com'), findsOneWidget);
  });

  testWidgets('AT-18 (APP-48): "Quay lại đăng nhập" và nút quay lại về APP-03', (tester) async {
    final app = await open(tester, canPop: false);

    await tapAndAdvance(tester, find.text('Quay lại đăng nhập'));

    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-18 (APP-48): nút quay lại về APP-03', (tester) async {
    final app = await open(tester, canPop: false);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-19 (APP-48): mở từ APP-51 thì email điền sẵn và khóa, ẩn "Quay lại đăng nhập"', (
    tester,
  ) async {
    await open(
      tester,
      args: const App48Args(
        email: 'minhanh@example.com',
        source: ForgotPasswordSource.changePassword,
      ),
    );

    expect(find.text('minhanh@example.com'), findsOneWidget);
    expect(find.text('Quay lại đăng nhập'), findsNothing);
    expect(tester.widget<EditableText>(email()).readOnly, isTrue);
  });

  testWidgets('AT-19 (APP-48): từ APP-51, nút quay lại về APP-51', (tester) async {
    final app = await openScreenApp(
      tester,
      location: '/settings/change-password',
      screens: {
        '/settings/change-password': const Text('APP-51'),
        Routes.app48ForgotPassword: const App48ForgotPasswordScreen(
          args: App48Args(
            email: 'minhanh@example.com',
            source: ForgotPasswordSource.changePassword,
          ),
        ),
      },
      overrides: [
        authApiProvider.overrideWithValue(api),
        loginDeviceProvider.overrideWith((_) async => _device),
      ],
    );
    app.router.push<void>(Routes.app48ForgotPassword).ignore();
    await advance(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(app.path, '/settings/change-password');
  });

  testWidgets(
    'AT-20 (APP-48): từ APP-51 đã tới APP-04, bấm quay lại để hủy thì về APP-51, không về APP-03',
    (tester) async {
      final app = await openScreenApp(
        tester,
        location: '/settings/change-password',
        screens: {
          '/settings/change-password': const Text('APP-51'),
          Routes.app48ForgotPassword: const App48ForgotPasswordScreen(
            args: App48Args(
              email: 'minhanh@example.com',
              source: ForgotPasswordSource.changePassword,
            ),
          ),
        },
        overrides: [
          authApiProvider.overrideWithValue(api),
          loginDeviceProvider.overrideWith((_) async => _device),
        ],
      );
      app.router.push<void>(Routes.app48ForgotPassword).ignore();
      await advance(tester);
      await tapAndAdvance(tester, send());
      expect(app.path, Routes.app04Otp);

      app.router.pop();
      await advance(tester);
      expect(app.path, Routes.app48ForgotPassword);
      await tapAndAdvance(tester, find.byType(GtBackButton));

      expect(app.path, '/settings/change-password');
      expect(app.path, isNot(Routes.app03Login));
    },
  );
}
