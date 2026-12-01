import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/app_router.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:material_ui/material_ui.dart';

class GoTogetherApp extends ConsumerWidget {
  const GoTogetherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: env.isDev ? 'GoTogether Dev' : 'GoTogether',
      theme: GtTheme.light(),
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
              color: GtColors.mustard,
              textStyle: const TextStyle(
                color: GtColors.ink,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
              child: child ?? const SizedBox.shrink(),
            )
          : child ?? const SizedBox.shrink(),
    );
  }
}
