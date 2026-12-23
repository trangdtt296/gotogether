// Khung dựng chung cho test AT của các màn: router giả, API giả, không gọi mạng.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

DioException offline() =>
    DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);

DioException problem(int status, String code, [Map<String, dynamic>? params]) => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.badResponse,
  response: Response(
    requestOptions: RequestOptions(),
    statusCode: status,
    data: {'code': code, 'params': ?params},
  ),
);

/// Khung chờ tải chạy hiệu ứng liên tục nên không dùng được pumpAndSettle.
Future<void> advance(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapAndAdvance(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await advance(tester);
}

class ScreenTestApp {
  ScreenTestApp(this.container, this.router);

  final ProviderContainer container;
  final GoRouter router;

  ErrorBanner? get banner => container.read(systemOverlayControllerProvider).banner;

  String get path => router.routerDelegate.currentConfiguration.last.matchedLocation;
}

/// Mở [screens] (đường dẫn → màn thật) tại [location]; đường dẫn khác hiện chính đường dẫn đó.
Future<ScreenTestApp> openScreenApp(
  WidgetTester tester, {
  required String location,
  required Map<String, Widget> screens,
  List<Override> overrides = const [],
  List<GoRoute> routes = const [],
  GtDesign design = GtDesign.sunset,
}) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(GtToasts.instance.clear);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      for (final entry in screens.entries) GoRoute(path: entry.key, builder: (_, _) => entry.value),
      ...routes,
      GoRoute(path: '/:rest(.*)', builder: (_, state) => Text(state.matchedLocation)),
    ],
  );
  final container = ProviderContainer.test(retry: noProviderRetry, overrides: overrides);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: GtTheme.of(design), routerConfig: router),
    ),
  );
  await advance(tester);
  return ScreenTestApp(container, router);
}

List<String> toasts() => [for (final t in GtToasts.instance.value) t.message];
