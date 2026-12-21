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
import 'package:gotogether/features/auth/presentation/screens/app48_forgot_password_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app50_reset_password_screen.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:gotogether/features/settings/presentation/screens/app51_change_password_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements SettingsApi;

class _AuthApi extends Mock implements AuthApi;

class _Session extends Mock implements SessionRepository;

class _FakeChange extends Fake implements ChangePasswordRequest;

class _FakeReset extends Fake implements ResetPasswordRequest;

const _device = LoginDevice(
  deviceId: 'd1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);
const _email = 'minhanh@example.com';
const _old = 'Old@12345';
const _fresh = 'Secret@123';

void main() {
  late _Api api;
  late _AuthApi authApi;
  late _Session session;

  setUpAll(() {
    registerFallbackValue(_FakeChange());
    registerFallbackValue(_FakeReset());
  });

  setUp(() {
    api = _Api();
    authApi = _AuthApi();
    session = _Session();
    when(() => api.changePassword(any()))
        .thenAnswer((_) async => const SessionTokens(accessToken: 'a2', refreshToken: 'r2'));
    when(
      () => session.start(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
      ),
    ).thenAnswer((_) async {});
    when(() => session.clear()).thenAnswer((_) async {});
  });

  Future<ScreenTestApp> open(WidgetTester tester) async {
    final app = await openScreenApp(
      tester,
      location: Routes.app42Settings,
      screens: {
        Routes.app42Settings: const Text('APP-42'),
        Routes.app51ChangePassword: const App51ChangePasswordScreen(email: _email),
        Routes.app48ForgotPassword: const App48ForgotPasswordScreen(
          args: App48Args(email: _email, source: ForgotPasswordSource.changePassword),
        ),
        Routes.app50ResetPassword: App50ResetPasswordScreen(
          args: App50Args(
            email: _email,
            source: ForgotPasswordSource.changePassword,
            session: VerifyOtpResponse(
              flow: OtpFlow.resetPassword,
              verificationToken: 'tok',
              expiresAt: DateTime.now().add(const Duration(minutes: 10)),
            ),
          ),
        ),
      },
      overrides: [
        settingsApiProvider.overrideWithValue(api),
        authApiProvider.overrideWithValue(authApi),
        sessionRepositoryProvider.overrideWithValue(session),
        loginDeviceProvider.overrideWith((_) async => _device),
      ],
      routes: [GoRoute(path: Routes.app03Login, builder: (_, _) => const Text('APP-03'))],
    );
    app.router.push<void>(Routes.app51ChangePassword).ignore();
    await advance(tester);
    return app;
  }

  Finder field(int i) => find.byType(EditableText).at(i);
  Finder update() => find.widgetWithText(GtButton, 'Cập nhật mật khẩu');
  String text(WidgetTester tester, int i) => tester.widget<EditableText>(field(i)).controller.text;

  Future<void> fill(
    WidgetTester tester, {
    String current = _old,
    String? password,
    String? confirm,
  }) async {
    final p = password ?? _fresh;
    await tester.enterText(field(0), current);
    await tester.enterText(field(1), p);
    await tester.enterText(field(2), confirm ?? p);
    await advance(tester);
  }

  Future<void> submit(
    WidgetTester tester, {
    String current = _old,
    String? password,
    String? confirm,
  }) async {
    await fill(tester, current: current, password: password, confirm: confirm);
    await tapAndAdvance(tester, update());
  }

  testWidgets(
    'AT-01 (APP-51): thấy 3 ô trống, "Quên mật khẩu?", ghi chú đăng xuất, nút "Cập nhật mật khẩu"',
    (tester) async {
      await open(tester);

      expect(find.byType(EditableText), findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        expect(text(tester, i), isEmpty);
      }
      expect(find.textContaining('Mật khẩu hiện tại', findRichText: true), findsWidgets);
      expect(find.textContaining('Mật khẩu mới', findRichText: true), findsWidgets);
      expect(find.textContaining('Xác nhận mật khẩu mới', findRichText: true), findsWidgets);
      expect(find.text('Quên mật khẩu?'), findsOneWidget);
      expect(find.textContaining('thiết bị khác'), findsWidgets);
      expect(update(), findsOneWidget);
    },
  );

  testWidgets('AT-03 (APP-51): điều kiện đổi sang đạt khi gõ mật khẩu mới', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(find.bySemanticsLabel('Khác mật khẩu hiện tại, chưa đạt'), findsOneWidget);

    await tester.enterText(field(0), _old);
    await tester.enterText(field(1), _fresh);
    await advance(tester);

    expect(find.bySemanticsLabel('8–20 ký tự, đạt'), findsOneWidget);
    expect(find.bySemanticsLabel('Chữ hoa, chữ thường, số, ký tự đặc biệt, đạt'), findsOneWidget);
    expect(find.bySemanticsLabel('Khác mật khẩu hiện tại, đạt'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AT-04 (APP-51): mặc định cả ba ô ẩn; bấm con mắt ở một ô chỉ đổi ô đó', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    for (var i = 0; i < 3; i++) {
      expect(tester.widget<EditableText>(field(i)).obscureText, isTrue);
    }

    await tapAndAdvance(tester, find.bySemanticsLabel('Hiện mật khẩu').at(1));

    expect(tester.widget<EditableText>(field(0)).obscureText, isTrue);
    expect(tester.widget<EditableText>(field(1)).obscureText, isFalse);
    expect(tester.widget<EditableText>(field(2)).obscureText, isTrue);
    semantics.dispose();
  });

  testWidgets('AT-05 (APP-51): 3 ô trống thì MSG-51-01 dưới từng ô, không gọi máy chủ', (
    tester,
  ) async {
    await open(tester);

    await tapAndAdvance(tester, update());

    expect(find.text('Bạn nhập mật khẩu hiện tại nhé.'), findsOneWidget);
    expect(find.text('Bạn nhập mật khẩu mới nhé.'), findsOneWidget);
    expect(find.text('Bạn nhập xác nhận mật khẩu mới nhé.'), findsOneWidget);
    verifyNever(() => api.changePassword(any()));
  });

  testWidgets('AT-06 (APP-51): mật khẩu mới không đạt quy tắc thì MSG-51-02 dưới ô mật khẩu mới', (
    tester,
  ) async {
    await open(tester);

    await submit(tester, password: 'secret123');

    expect(find.text(msgBody(MsgCode.MSG_51_02)), findsOneWidget);
    verifyNever(() => api.changePassword(any()));
  });

  testWidgets('AT-07 (APP-51): mật khẩu mới giống ô hiện tại thì MSG-51-05, không gọi máy chủ', (
    tester,
  ) async {
    await open(tester);

    await submit(tester, current: _fresh, password: _fresh);

    expect(find.text(msgBody(MsgCode.MSG_51_05)), findsOneWidget);
    verifyNever(() => api.changePassword(any()));
  });

  testWidgets('AT-08 (APP-51): xác nhận khác thì MSG-51-07 dưới ô xác nhận', (tester) async {
    await open(tester);

    await submit(tester, confirm: 'Khac@1234');

    expect(find.text(msgBody(MsgCode.MSG_51_07)), findsOneWidget);
    verifyNever(() => api.changePassword(any()));
  });

  testWidgets(
    'AT-09 (APP-51): sai mật khẩu hiện tại thì MSG-51-03 kèm số lần còn lại, giữ nguyên các ô',
    (tester) async {
      when(() => api.changePassword(any())).thenThrow(problem(400, 'MSG-51-03', {'n': 3}));
      await open(tester);

      await submit(tester, current: 'Sai@12345');

      expect(find.textContaining('3'), findsWidgets);
      expect(find.text(msgBody(MsgCode.MSG_51_03, {'n': 3})), findsOneWidget);
      expect(text(tester, 0), 'Sai@12345');
      expect(text(tester, 1), _fresh);
      expect(text(tester, 2), _fresh);
    },
  );

  testWidgets('AT-10 (APP-51): sai tới số lần tối đa thì popup MSG-51-04, vẫn đăng nhập', (
    tester,
  ) async {
    when(() => api.changePassword(any()))
        .thenThrow(problem(429, 'MSG-51-04', {'số lần tối đa': 5, 'số phút': 15}));
    final app = await open(tester);

    await submit(tester, current: 'Sai@12345');

    expect(find.text(msgInfo(MsgCode.MSG_51_04).title), findsOneWidget);
    expect(find.text('Quên mật khẩu?'), findsWidgets);
    expect(find.text('Đã hiểu'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Đã hiểu'));
    expect(app.path, Routes.app51ChangePassword);
    verifyNever(() => session.clear());
  });

  testWidgets('AT-11 (APP-51): đang khóa tạm, nhập đúng mật khẩu vẫn nhận popup MSG-51-04', (
    tester,
  ) async {
    when(() => api.changePassword(any()))
        .thenThrow(problem(429, 'MSG-51-04', {'số lần tối đa': 5, 'số phút': 15}));
    await open(tester);

    await submit(tester);

    expect(find.text(msgInfo(MsgCode.MSG_51_04).title), findsOneWidget);
  });

  testWidgets('AT-12 (APP-51): đổi thành công thì lưu phiên mới của thiết bị này và về APP-42', (
    tester,
  ) async {
    final app = await open(tester);

    await submit(tester);

    final sent =
        verify(() => api.changePassword(captureAny())).captured.single as ChangePasswordRequest;
    expect(sent.currentPassword, _old);
    expect(sent.newPassword, _fresh);
    verify(() => session.start(accessToken: 'a2', refreshToken: 'r2')).called(1);
    verifyNever(() => session.clear());
    expect(app.path, Routes.app42Settings);
  });

  testWidgets('AT-14 (APP-51): "Quên mật khẩu?" mở APP-48 với email điền sẵn và khóa', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Quên mật khẩu?'));

    expect(app.path, Routes.app48ForgotPassword);
    expect(find.text(_email), findsOneWidget);
    expect(find.text('Quay lại đăng nhập'), findsNothing);
    expect(tester.widget<EditableText>(find.byType(EditableText)).readOnly, isTrue);
  });

  testWidgets(
    'AT-15 (APP-51): đặt lại thành công qua "Quên mật khẩu?" thì xóa phiên trên máy, về APP-03',
    (tester) async {
      when(() => authApi.resetPassword(any()))
          .thenAnswer((_) async => const ResetPasswordResponse(passwordCreated: false));
      final app = await open(tester);
      app.router.push<void>(Routes.app50ResetPassword).ignore();
      await advance(tester);

      await tester.enterText(find.byType(EditableText).at(0), _fresh);
      await tester.enterText(find.byType(EditableText).at(1), _fresh);
      await advance(tester);
      await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu mật khẩu'));

      verify(() => session.clear()).called(1);
      expect(app.path, Routes.app03Login);
    },
  );

  testWidgets('AT-16 (APP-51): bấm quay lại ở APP-48 thì về APP-51, mật khẩu giữ nguyên', (
    tester,
  ) async {
    final app = await open(tester);
    await tapAndAdvance(tester, find.text('Quên mật khẩu?'));

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(app.path, Routes.app51ChangePassword);
    verifyNever(() => api.changePassword(any()));
    verifyNever(() => session.clear());
  });

  testWidgets(
    'AT-17 (APP-51): có ô đã nhập, bấm quay lại thì popup MSG-51-08; "Ở lại" đóng popup',
    (tester) async {
      final app = await open(tester);
      await tester.enterText(field(0), _old);
      await advance(tester);

      await tapAndAdvance(tester, find.byType(GtBackButton));
      expect(find.text(msgInfo(MsgCode.MSG_51_08).title), findsOneWidget);
      await tapAndAdvance(tester, find.text('Ở lại'));

      expect(find.text(msgInfo(MsgCode.MSG_51_08).title), findsNothing);
      expect(app.path, Routes.app51ChangePassword);
      expect(text(tester, 0), _old);
    },
  );

  testWidgets('AT-17 (APP-51): "Bỏ" về APP-42, mật khẩu không đổi', (tester) async {
    final app = await open(tester);
    await tester.enterText(field(0), _old);
    await advance(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));
    await tapAndAdvance(tester, find.text('Bỏ'));

    expect(app.path, Routes.app42Settings);
    verifyNever(() => api.changePassword(any()));
  });

  testWidgets('AT-17 (APP-51): Back (Android) cũng hỏi MSG-51-08', (tester) async {
    await open(tester);
    await tester.enterText(field(2), 'x');
    await advance(tester);

    await tester.binding.handlePopRoute();
    await advance(tester);

    expect(find.text(msgInfo(MsgCode.MSG_51_08).title), findsOneWidget);
  });

  testWidgets('AT-18 (APP-51): chưa nhập ô nào, bấm quay lại thì về APP-42 ngay, không hỏi', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(find.text(msgInfo(MsgCode.MSG_51_08).title), findsNothing);
    expect(app.path, Routes.app42Settings);
  });

  testWidgets('AT-19 (APP-51): đang xử lý thì nút khóa, không gửi trùng', (tester) async {
    final pending = Completer<SessionTokens>();
    when(() => api.changePassword(any())).thenAnswer((_) => pending.future);
    await open(tester);
    await fill(tester);

    await tester.tap(update());
    await tester.pump();
    await tester.tap(
      find.byWidgetPredicate((w) => w is GtButton && w.isLoading),
      warnIfMissed: false,
    );
    await tester.pump();

    verify(() => api.changePassword(any())).called(1);
    pending.complete(const SessionTokens(accessToken: 'a2', refreshToken: 'r2'));
    await advance(tester);
  });

  testWidgets('AT-20 (APP-51): mất mạng thì banner MSG-47-01, giữ nguyên nội dung', (tester) async {
    when(() => api.changePassword(any())).thenThrow(offline());
    final app = await open(tester);

    await submit(tester);

    expect(app.banner, ErrorBanner.network);
    expect(text(tester, 0), _old);
    expect(app.path, Routes.app51ChangePassword);
  });

  testWidgets('AT-21 (APP-51): máy chủ lỗi thì banner MSG-47-08, giữ nguyên nội dung', (
    tester,
  ) async {
    when(() => api.changePassword(any())).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    await submit(tester);

    expect(app.banner, ErrorBanner.server);
    expect(text(tester, 1), _fresh);
  });
}
