import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/theme/gt_theme.dart';
import '../design_system/tokens/gt_colors.dart';
import 'env/app_env.dart';
import 'router/app_router.dart';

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
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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
