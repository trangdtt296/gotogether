import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_controller.dart';
import 'package:gotogether/features/auth/presentation/screens/app03_login_screen.dart';

import '../../support/screen_test_app.dart';

/// Controller giả: đăng nhập trả về đúng [effect] cho trước.
class _Controller extends App03LoginController {
  _Controller(this.effect);

  final LoginEffect effect;

  @override
  Future<void> trackView(Object? source) async {}

  @override
  Future<LoginEffect> submit(String identifier, String password) async => effect;
}

void main() {
  Future<ScreenTestApp> login(WidgetTester tester, LoginEffect effect) async {
    final app = await openScreenApp(
      tester,
      location: Routes.app03Login,
      screens: {Routes.app03Login: const App03LoginScreen()},
      overrides: [app03LoginControllerProvider.overrideWith(() => _Controller(effect))],
    );
    await tapAndAdvance(tester, find.text('Đăng nhập').last);
    return app;
  }

  testWidgets('A8 (APP-03): khôi phục tài khoản xong thì hiện MSG-03-14 và vào Trang chủ', (
    tester,
  ) async {
    final app = await login(
      tester,
      const LoginNavigate(Routes.app07Home, toastMsgCode: MsgCode.MSG_03_14),
    );

    expect(app.path, Routes.app07Home);
    expect(toasts(), contains(msgBody(MsgCode.MSG_03_14)));
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('APP-03: đăng nhập thường thì vào Trang chủ, không hiện thông báo', (tester) async {
    final app = await login(tester, const LoginNavigate(Routes.app07Home));

    expect(app.path, Routes.app07Home);
    expect(toasts(), isEmpty);
  });
}
