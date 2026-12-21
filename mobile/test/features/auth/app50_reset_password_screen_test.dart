import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/auth/session_repository.dart';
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
import 'package:gotogether/features/auth/presentation/screens/app50_reset_password_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements AuthApi;

class _Session extends Mock implements SessionRepository;

class _FakeReset extends Fake implements ResetPasswordRequest;

class _FakeCancel extends Fake implements CancelResetPasswordRequest;

const _device = LoginDevice(
  deviceId: 'd1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);
const _email = 'minhanh@example.com';
const _strong = 'Secret@123';

void main() {
  late _Api api;
  late _Session session;
  Object? loginExtra;

  setUpAll(() {
    registerFallbackValue(_FakeReset());
    registerFallbackValue(_FakeCancel());
  });

  setUp(() {
    api = _Api();
    session = _Session();
    loginExtra = null;
    when(() => api.resetPassword(any()))
        .thenAnswer((_) async => const ResetPasswordResponse(passwordCreated: false));
    when(() => api.cancelResetPassword(any())).thenAnswer((_) async {});
    when(() => session.clear()).thenAnswer((_) async {});
  });

  Future<ScreenTestApp> open(
    WidgetTester tester, {
    ForgotPasswordSource source = ForgotPasswordSource.login,
    bool forgotBelow = false,
  }) async {
    final screen = App50ResetPasswordScreen(
      args: App50Args(
        email: _email,
        source: source,
        session: VerifyOtpResponse(
          flow: OtpFlow.resetPassword,
          verificationToken: 'tok-1',
          expiresAt: DateTime.now().add(const Duration(minutes: 10)),
        ),
      ),
    );
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {'/start': const SizedBox(), Routes.app50ResetPassword: screen},
      overrides: [
        authApiProvider.overrideWithValue(api),
        sessionRepositoryProvider.overrideWithValue(session),
        loginDeviceProvider.overrideWith((_) async => _device),
      ],
      routes: [
        GoRoute(
          path: Routes.app03Login,
          builder: (_, s) {
            loginExtra = s.extra;
            return const Text('APP-03');
          },
        ),
        GoRoute(path: Routes.app48ForgotPassword, builder: (_, _) => const Text('APP-48')),
      ],
    );
    if (forgotBelow) {
      app.router.push<void>(Routes.app48ForgotPassword).ignore();
      await advance(tester);
    }
    app.router.push<void>(Routes.app50ResetPassword).ignore();
    await advance(tester);
    return app;
  }

  Finder field(int i) => find.byType(EditableText).at(i);
  Finder save() => find.widgetWithText(GtButton, 'Lưu mật khẩu');

  Future<void> fill(WidgetTester tester, String password, [String? confirm]) async {
    await tester.enterText(field(0), password);
    await tester.enterText(field(1), confirm ?? password);
    await advance(tester);
  }

  Future<void> submit(WidgetTester tester, String password, [String? confirm]) async {
    await fill(tester, password, confirm);
    await tapAndAdvance(tester, save());
  }

  testWidgets(
    'AT-01 (APP-50): thấy tiêu đề, email in đậm, 2 ô trống, điều kiện, nút "Lưu mật khẩu"',
    (tester) async {
      await open(tester);

      expect(find.text('Đặt mật khẩu mới'), findsOneWidget);
      expect(find.textContaining(_email, findRichText: true), findsOneWidget);
      expect(find.byType(EditableText), findsNWidgets(2));
      expect(tester.widget<EditableText>(field(0)).controller.text, isEmpty);
      expect(tester.widget<EditableText>(field(1)).controller.text, isEmpty);
      expect(find.text('8–20 ký tự'), findsWidgets);
      expect(find.text('Chữ hoa, chữ thường, số, ký tự đặc biệt'), findsOneWidget);
      expect(save(), findsOneWidget);
    },
  );

  testWidgets(
    'AT-02 (APP-50): gõ mật khẩu hợp lệ thì điều kiện đổi sang đạt; không gõ quá 20 ký tự',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(find.bySemanticsLabel('8–20 ký tự, chưa đạt'), findsOneWidget);

      await tester.enterText(field(0), _strong);
      await advance(tester);

      expect(find.bySemanticsLabel('8–20 ký tự, đạt'), findsOneWidget);
      expect(find.bySemanticsLabel('Chữ hoa, chữ thường, số, ký tự đặc biệt, đạt'), findsOneWidget);
      await tester.enterText(field(0), 'Aa@1${'x' * 30}');
      await advance(tester);
      expect(tester.widget<EditableText>(field(0)).controller.text.length, lessThanOrEqualTo(20));
      semantics.dispose();
    },
  );

  testWidgets('AT-03 (APP-50): mặc định cả hai ô ẩn; bấm con mắt ở một ô chỉ đổi ô đó', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(tester.widget<EditableText>(field(0)).obscureText, isTrue);
    expect(tester.widget<EditableText>(field(1)).obscureText, isTrue);

    await tapAndAdvance(tester, find.bySemanticsLabel('Hiện mật khẩu').first);

    expect(tester.widget<EditableText>(field(0)).obscureText, isFalse);
    expect(tester.widget<EditableText>(field(1)).obscureText, isTrue);
    semantics.dispose();
  });

  testWidgets('AT-04 (APP-50): hai ô trống thì MSG-50-01 dưới từng ô, không gọi máy chủ', (
    tester,
  ) async {
    await open(tester);

    await tapAndAdvance(tester, save());

    expect(find.text('Bạn nhập mật khẩu mới nhé.'), findsOneWidget);
    expect(find.text('Bạn nhập xác nhận mật khẩu mới nhé.'), findsOneWidget);
    verifyNever(() => api.resetPassword(any()));
  });

  for (final bad in ['secret@123', 'Secret123', 'Secret @123', 'Ab@1']) {
    testWidgets('AT-05 (APP-50): mật khẩu "$bad" không hợp lệ thì MSG-50-02 dưới ô Mật khẩu mới', (
      tester,
    ) async {
      await open(tester);

      await submit(tester, bad);

      expect(find.text(msgBody(MsgCode.MSG_50_02)), findsOneWidget);
      verifyNever(() => api.resetPassword(any()));
    });
  }

  testWidgets('AT-06 (APP-50): xác nhận khác thì MSG-50-07 dưới ô Xác nhận', (tester) async {
    await open(tester);

    await submit(tester, _strong, 'Khac@1234');

    expect(find.text(msgBody(MsgCode.MSG_50_07)), findsOneWidget);
    verifyNever(() => api.resetPassword(any()));
  });

  testWidgets(
    'AT-07 (APP-50): trùng mật khẩu hiện tại thì MSG-50-04 dưới ô Mật khẩu mới và xóa 2 ô',
    (tester) async {
      when(() => api.resetPassword(any())).thenThrow(problem(400, 'MSG-50-04'));
      await open(tester);

      await submit(tester, _strong);

      expect(find.text(msgBody(MsgCode.MSG_50_04)), findsOneWidget);
      expect(tester.widget<EditableText>(field(0)).controller.text, isEmpty);
      expect(tester.widget<EditableText>(field(1)).controller.text, isEmpty);
    },
  );

  testWidgets(
    'AT-08 (APP-50): tài khoản chưa có mật khẩu thì app không tự chặn trùng mật khẩu cũ, lưu bình thường',
    (tester) async {
      when(() => api.resetPassword(any()))
          .thenAnswer((_) async => const ResetPasswordResponse(passwordCreated: true));
      final app = await open(tester);

      await submit(tester, _strong);

      expect(find.text(msgBody(MsgCode.MSG_50_04)), findsNothing);
      expect(app.path, Routes.app03Login);
    },
  );

  testWidgets('AT-09 (APP-50): lưu thành công thì về APP-03, toast MSG-50-03, ô email điền sẵn', (
    tester,
  ) async {
    final app = await open(tester);

    await submit(tester, _strong);

    final sent =
        verify(() => api.resetPassword(captureAny())).captured.single as ResetPasswordRequest;
    expect(sent.resetToken, 'tok-1');
    expect(sent.password, _strong);
    verifyNever(() => session.clear());
    expect(app.path, Routes.app03Login);
    expect(
      loginExtra,
      isA<App03LoginArgs>()
          .having((a) => a.passwordResetDone, 'toast', isTrue)
          .having((a) => a.prefillIdentifier, 'email', _email),
    );
  });

  testWidgets(
    'AT-10 (APP-50): đặt mật khẩu lần đầu qua "Quên mật khẩu?" thì về APP-03, không xóa phiên trên máy',
    (tester) async {
      when(() => api.resetPassword(any()))
          .thenAnswer((_) async => const ResetPasswordResponse(passwordCreated: true));
      final app = await open(tester);

      await submit(tester, _strong);

      expect(app.path, Routes.app03Login);
      expect(loginExtra, isA<App03LoginArgs>().having((a) => a.passwordResetDone, 'toast', isTrue));
      verifyNever(() => session.clear());
    },
  );

  testWidgets('AT-12 (APP-50): mở từ APP-51, lưu xong thì xóa phiên trên máy và về APP-03', (
    tester,
  ) async {
    final app = await open(tester, source: ForgotPasswordSource.changePassword);

    await submit(tester, _strong);

    verify(() => session.clear()).called(1);
    expect(app.path, Routes.app03Login);
  });

  testWidgets(
    'AT-13 (APP-50): phiên hết hạn thì popup MSG-50-05; "Gửi lại mã" mở APP-48 với email điền sẵn',
    (tester) async {
      when(() => api.resetPassword(any())).thenThrow(problem(400, 'MSG-50-05'));
      final app = await open(tester, forgotBelow: true);

      await submit(tester, _strong);
      expect(find.text(msgInfo(MsgCode.MSG_50_05).title), findsOneWidget);
      await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_50_05).buttonLabels.first));

      expect(app.path, Routes.app48ForgotPassword);
      verify(() => api.resetPassword(any())).called(1);
    },
  );

  testWidgets('AT-14 (APP-50): bấm quay lại thì popup MSG-50-06; "Ở lại" giữ nội dung', (
    tester,
  ) async {
    await open(tester);
    await fill(tester, _strong);

    await tapAndAdvance(tester, find.byType(GtBackButton));
    expect(find.text(msgInfo(MsgCode.MSG_50_06).title), findsOneWidget);
    await tapAndAdvance(tester, find.text('Ở lại'));

    expect(find.text(msgInfo(MsgCode.MSG_50_06).title), findsNothing);
    expect(tester.widget<EditableText>(field(0)).controller.text, _strong);
  });

  testWidgets('AT-14 (APP-50): Back (Android) cũng hiện popup MSG-50-06', (tester) async {
    await open(tester);

    await tester.binding.handlePopRoute();
    await advance(tester);

    expect(find.text(msgInfo(MsgCode.MSG_50_06).title), findsOneWidget);
  });

  testWidgets('AT-15 (APP-50): luồng từ APP-03, "Hủy" thì hủy phiên đặt lại và về APP-03', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));
    await tapAndAdvance(tester, find.text('Hủy'));

    final cancel =
        verify(() => api.cancelResetPassword(captureAny())).captured.single
            as CancelResetPasswordRequest;
    expect(cancel.resetToken, 'tok-1');
    verifyNever(() => api.resetPassword(any()));
    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-16 (APP-50): luồng từ APP-51, "Hủy" thì về màn hình đã mở luồng', (tester) async {
    final app = await openScreenApp(
      tester,
      location: '/settings/change-password',
      screens: {
        '/settings/change-password': const Text('APP-51'),
        Routes.app48ForgotPassword: const Text('APP-48'),
        Routes.app50ResetPassword: App50ResetPasswordScreen(
          args: App50Args(
            email: _email,
            source: ForgotPasswordSource.changePassword,
            session: VerifyOtpResponse(
              flow: OtpFlow.resetPassword,
              verificationToken: 'tok-1',
              expiresAt: DateTime.now().add(const Duration(minutes: 10)),
            ),
          ),
        ),
      },
      overrides: [
        authApiProvider.overrideWithValue(api),
        sessionRepositoryProvider.overrideWithValue(session),
        loginDeviceProvider.overrideWith((_) async => _device),
      ],
    );
    app.router.push<void>(Routes.app48ForgotPassword).ignore();
    await advance(tester);
    app.router.push<void>(Routes.app50ResetPassword).ignore();
    await advance(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));
    await tapAndAdvance(tester, find.text('Hủy'));

    expect(app.path, '/settings/change-password');
    verify(() => api.cancelResetPassword(any())).called(1);
  });

  testWidgets('AT-17 (APP-50): đang xử lý thì nút khóa, không gửi trùng', (tester) async {
    final pending = Completer<ResetPasswordResponse>();
    when(() => api.resetPassword(any())).thenAnswer((_) => pending.future);
    await open(tester);
    await fill(tester, _strong);

    await tester.tap(save());
    await tester.pump();
    await tester.tap(
      find.byWidgetPredicate((w) => w is GtButton && w.isLoading),
      warnIfMissed: false,
    );
    await tester.pump();

    verify(() => api.resetPassword(any())).called(1);
    pending.complete(const ResetPasswordResponse(passwordCreated: false));
    await advance(tester);
  });

  testWidgets('AT-18 (APP-50): mất mạng thì banner MSG-47-01, giữ nguyên nội dung', (tester) async {
    when(() => api.resetPassword(any())).thenThrow(offline());
    final app = await open(tester);

    await submit(tester, _strong);

    expect(app.banner, ErrorBanner.network);
    expect(tester.widget<EditableText>(field(0)).controller.text, _strong);
    expect(app.path, Routes.app50ResetPassword);
  });

  testWidgets('AT-19 (APP-50): máy chủ lỗi thì banner MSG-47-08, giữ nguyên nội dung', (
    tester,
  ) async {
    when(() => api.resetPassword(any())).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    await submit(tester, _strong);

    expect(app.banner, ErrorBanner.server);
    expect(tester.widget<EditableText>(field(0)).controller.text, _strong);
  });
}
