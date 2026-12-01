import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/features/home/presentation/screens/app07_home_screen.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app01_splash_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: Routes.app01Splash,
    routes: [
      GoRoute(
        path: Routes.app01Splash,
        builder: (context, state) => const App01SplashScreen(),
      ),
      GoRoute(
        path: Routes.app07Home,
        builder: (context, state) => const App07HomeScreen(),
      ),
    ],
  );
}
