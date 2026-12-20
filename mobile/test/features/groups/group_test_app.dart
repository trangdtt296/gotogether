// Khung dựng chung cho test AT của các màn nhóm.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockGroupsApi extends Mock implements GroupsApi;

DioException offline() =>
    DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);

DioException problem(int status, String code) => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.badResponse,
  response: Response(requestOptions: RequestOptions(), statusCode: status, data: {'code': code}),
);

/// Khung chờ tải chạy hiệu ứng liên tục nên không dùng được pumpAndSettle.
Future<void> advance(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class GroupTestApp {
  GroupTestApp(this.container, this.router);

  final ProviderContainer container;
  final GoRouter router;

  ErrorBanner? get banner => container.read(systemOverlayControllerProvider).banner;

  String get path => router.routerDelegate.currentConfiguration.last.matchedLocation;
}

/// Mở [screens] (đường dẫn → màn thật); đường dẫn khác hiện chữ là chính đường dẫn đó.
Future<GroupTestApp> openGroupApp(
  WidgetTester tester, {
  required MockGroupsApi api,
  required String location,
  required Map<String, Widget> screens,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(GtToasts.instance.clear);
  const stubs = [
    '/groups',
    '/groups/new',
    '/groups/join',
    '/groups/:id',
    '/groups/:id/manage',
    '/groups/:id/invite',
  ];
  final router = GoRouter(
    initialLocation: location,
    routes: [
      for (final entry in screens.entries) GoRoute(path: entry.key, builder: (_, _) => entry.value),
      for (final path in stubs)
        if (!screens.containsKey(path))
          GoRoute(path: path, builder: (_, state) => Text(state.matchedLocation)),
    ],
  );
  final container = ProviderContainer.test(
    retry: noProviderRetry,
    overrides: [groupsApiProvider.overrideWithValue(api), ...overrides],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: GtTheme.light(), routerConfig: router),
    ),
  );
  await advance(tester);
  return GroupTestApp(container, router);
}

List<String> toasts() => [for (final t in GtToasts.instance.value) t.message];
