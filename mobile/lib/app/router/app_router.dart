import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/features/home/presentation/screens/app07_home_screen.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app01_splash_controller.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app01_splash_screen.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app02_onboarding_screen.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app03_login_screen.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app05_profile_setup_screen.dart';
import 'package:gotogether/features/system_status/presentation/widgets/system_overlay_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Hiệu ứng mờ dần 200 ms khi rời APP-01 (APP-01 bước 6); tắt nếu bật giảm chuyển động (NFR-03).
CustomTransitionPage<void> _fadePage(BuildContext context, GoRouterState state, Widget child) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, _, child) =>
        reduceMotion ? child : FadeTransition(opacity: animation, child: child),
  );
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: Routes.app01Splash,
    routes: [
      // APP-01 BR-12: nằm ngoài ShellRoute nên không bao giờ hiện banner/hộp thoại APP-47.
      GoRoute(path: Routes.app01Splash, builder: (context, state) => const App01SplashScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            SystemOverlayHost(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.app02Onboarding,
            // APP-02 cách mở 2 (từ APP-42): context.push('${Routes.app02Onboarding}?source=settings').
            pageBuilder: (context, state) => _fadePage(
              context,
              state,
              App02OnboardingScreen(
                source: OnboardingSource.parse(state.uri.queryParameters['source']),
              ),
            ),
          ),
          GoRoute(
            path: Routes.app03Login,
            pageBuilder: (context, state) => _fadePage(
              context,
              state,
              App03LoginScreen(initialNotice: state.extra as SplashNavNotice?),
            ),
          ),
          GoRoute(
            path: Routes.app05ProfileSetup,
            pageBuilder: (context, state) =>
                _fadePage(context, state, const App05ProfileSetupScreen()),
          ),
          GoRoute(
            path: Routes.app07Home,
            pageBuilder: (context, state) => _fadePage(context, state, const App07HomeScreen()),
          ),
        ],
      ),
    ],
  );
}
