import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/app_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/features/auth/domain/login_notice.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/notifications/presentation/push_opener.dart';
import 'package:gotogether/features/settings/data/push_registrar.dart';
import 'package:material_ui/material_ui.dart';

class GoTogetherApp extends ConsumerWidget {
  const GoTogetherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvProvider);
    final router = ref.watch(appRouterProvider);
    // APP-07 BR-14: phiên hết hạn / bị hủy (làm mới token bị từ chối) → APP-03, toast MSG-01-04;
    // bị admin khóa → popup MSG-01-05 (ADM-16 AT-02)
    ref.listen(sessionExpiryProvider, (_, _) {
      final locked = ref.read(sessionExpiryProvider.notifier).accountLocked;
      router.go(
        Routes.app03Login,
        extra: App03LoginArgs(
          notice: locked ? LoginNotice.accountLocked : LoginNotice.sessionExpired,
        ),
      );
    });
    // Thông báo đẩy: đăng ký mã của máy khi mở app đã có phiên và mỗi khi bắt đầu phiên mới
    final registrar = ref.watch(pushRegistrarProvider);
    ref
      ..listen(sessionStartedProvider, (_, _) => unawaited(registrar.sync()))
      // APP-39 AC-01: bấm thông báo đẩy thì mở màn đích
      ..watch(pushOpenerProvider);
    return MaterialApp.router(
      title: env.isDev ? 'GoTogether Dev' : 'GoTogether',
      // APP-42 BR-14: bộ giao diện người dùng chọn trong Cài đặt
      theme: GtTheme.light(ref.watch(appDesignProvider)),
      darkTheme: GtTheme.dark(),
      // Bản tối đã có token; bật ThemeMode.system khi các màn hình đã nghiệm thu ở theme tối
      themeMode: ThemeMode.light,
      routerConfig: router,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      // material_ui gom chuỗi bản địa của Flutter, Material, Cupertino (Flutter 3.47)
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => env.isDev
          ? Banner(
              message: 'DEV',
              location: BannerLocation.topEnd,
              color: GtColors.light.brandMustard,
              textStyle: TextStyle(
                color: GtColors.light.brandInk,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
              child: child ?? const SizedBox.shrink(),
            )
          : child ?? const SizedBox.shrink(),
    );
  }
}
