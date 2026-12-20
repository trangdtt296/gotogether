import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';

/// 5 màn hình chính là tab: chuyển tab bằng `go`, màn khác mở chồng để còn quay lại.
const Set<String> _tabs = {
  Routes.app07Home,
  Routes.app11Groups,
  Routes.app22Passport,
  Routes.app27Leaderboard,
  Routes.app40Profile,
};

/// Mở màn đích của một thông báo (APP-39 BR-01).
Future<void> openAppRoute(GoRouter router, String route) async {
  if (_tabs.contains(route)) {
    router.go(route);
  } else {
    await router.push<void>(route);
  }
}
