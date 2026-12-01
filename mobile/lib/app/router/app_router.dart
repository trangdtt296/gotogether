import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/app07_home_screen.dart';
import '../../features/onboarding/presentation/screens/app01_splash_screen.dart';
import 'routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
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
});
