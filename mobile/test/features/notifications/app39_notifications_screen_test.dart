import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/notifications/data/notifications_api.dart';
import 'package:gotogether/features/notifications/domain/notification_models.dart';
import 'package:gotogether/features/notifications/presentation/screens/app39_notifications_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements NotificationsApi;

AppNotification _n(
  int id,
  String type,
  String body, {
  bool read = false,
  String? route,
  DateTime? at,
}) => AppNotification(
  id: id,
  type: type,
  category: 'GROUP_ACTIVITY',
  body: body,
  createdAt: at ?? DateTime.now(),
  read: read,
  route: route,
);

NotificationList _list(List<AppNotification> items, {bool hasMore = false}) => NotificationList(
  items: items,
  hasMore: hasMore,
  unreadCount: items.where((n) => !n.read).length,
);

int _dots(WidgetTester tester) => tester.widgetList<Container>(find.byType(Container)).where((c) {
  final d = c.decoration;
  return d is BoxDecoration && d.shape == BoxShape.circle && c.constraints?.maxWidth == GtSpace.s2;
}).length;

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(() => api.markRead(any())).thenAnswer((_) async {});
    when(api.markAllRead).thenAnswer((_) async {});
    when(() => api.list()).thenAnswer(
      (_) async => _list([
        _n(3, 'MSG-39-06', 'Bạn đã vào nhóm Đi Đâu Đó.', route: '/groups/3'),
        _n(
          2,
          'MSG-26-01',
          'Bạn nhận huy hiệu mới.',
          read: true,
          route: '/me/collection',
          at: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ]),
    );
  });

  Future<ScreenTestApp> open(WidgetTester tester) async {
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {'/notifications': const App39NotificationsScreen()},
      overrides: [notificationsApiProvider.overrideWithValue(api)],
    );
    app.router.push<void>('/notifications').ignore();
    await advance(tester);
    return app;
  }

  Future<void> tapRoute(WidgetTester tester, String type, String route, String body) async {
    when(() => api.list()).thenAnswer((_) async => _list([_n(9, type, body, route: route)]));
  }

  testWidgets('AT-01 (APP-39): chia "Hôm nay", "Trước đó"; chưa đọc có chấm; có nút "Đọc hết"', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('Trước đó'), findsOneWidget);
    expect(_dots(tester), 1);
    expect(find.text('Đọc hết'), findsOneWidget);
    final unread = tester.widget<Text>(find.text('Bạn đã vào nhóm Đi Đâu Đó.'));
    final read = tester.widget<Text>(find.text('Bạn nhận huy hiệu mới.'));
    expect(unread.style!.fontWeight!.value, greaterThan(read.style!.fontWeight!.value));
  });

  testWidgets('AT-02 (APP-39): chưa có thông báo thì hiện khối trống', (tester) async {
    when(() => api.list()).thenAnswer((_) async => _list([]));
    await open(tester);

    expect(find.text('Chưa có thông báo nào.'), findsOneWidget);
    expect(find.text('Khi nhóm bạn hoạt động, thông báo sẽ hiện ở đây.'), findsOneWidget);
  });

  testWidgets('AT-03 (APP-39): bấm thông báo chưa đọc thì đánh dấu đã đọc và mở màn đích', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Bạn đã vào nhóm Đi Đâu Đó.'));

    verify(() => api.markRead(3)).called(1);
    expect(app.path, '/groups/3');
    app.router.pop();
    await advance(tester);
    expect(_dots(tester), 0);
  });

  testWidgets('BR-01 (ADM-21): thông báo đội vận hành gửi hiện cả tiêu đề, mở đúng màn đích, '
      'đã "Đọc hết" vẫn báo máy chủ là đã mở', (tester) async {
    when(() => api.list()).thenAnswer(
      (_) async => _list([
        _n(
          7,
          'MANUAL',
          'Rủ nhóm đi ngay!',
          read: true,
          route: '/groups/3',
        ).copyWith(title: 'Tuần này đi đâu?'),
      ]),
    );
    final app = await open(tester);

    expect(find.text('Tuần này đi đâu?'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Rủ nhóm đi ngay!'));

    verify(() => api.markRead(7)).called(1);
    expect(app.path, '/groups/3');
  });

  testWidgets('AT-04 (APP-39): thông báo huy hiệu mở APP-26', (tester) async {
    await tapRoute(
      tester,
      'MSG-26-01',
      '/me/collection',
      'Bạn nhận huy hiệu "Chuyến đi đầu tiên".',
    );
    final app = await open(tester);

    await tapAndAdvance(tester, find.textContaining('huy hiệu'));

    expect(app.path, '/me/collection');
  });

  testWidgets('AT-05 (APP-39): thông báo đề xuất đổi trạng thái mở APP-44 của đề xuất đó', (
    tester,
  ) async {
    await tapRoute(tester, 'MSG-31-01', '/me/proposals/7', 'Đề xuất của bạn đã đổi trạng thái.');
    final app = await open(tester);

    await tapAndAdvance(tester, find.textContaining('Đề xuất'));

    expect(app.path, '/me/proposals/7');
  });

  testWidgets('AT-06 (APP-39): thông báo nhóm hoàn thành nhiệm vụ mở tem ở APP-23', (tester) async {
    await tapRoute(tester, 'MSG-19-01', '/missions/5/stamp', 'Nhóm vừa hoàn thành nhiệm vụ.');
    final app = await open(tester);

    await tapAndAdvance(tester, find.textContaining('hoàn thành'));

    expect(app.path, '/missions/5/stamp');
  });

  testWidgets('AT-07 (APP-39): thông báo có người xin vào nhóm mở APP-16', (tester) async {
    await tapRoute(tester, 'MSG-39-05', '/groups/3/manage', 'An muốn vào nhóm Đi Đâu Đó.');
    final app = await open(tester);

    await tapAndAdvance(tester, find.textContaining('muốn vào nhóm'));

    expect(app.path, '/groups/3/manage');
  });

  testWidgets('AT-08 (APP-39): thông báo yêu cầu được duyệt mở APP-15', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Bạn đã vào nhóm Đi Đâu Đó.'));

    expect(app.path, '/groups/3');
  });

  testWidgets('AT-09 (APP-39): bị từ chối, bị xóa khỏi nhóm, nhóm giải tán thì mở APP-11', (
    tester,
  ) async {
    for (final (type, body) in [
      ('MSG-14-10', 'Yêu cầu vào nhóm đã bị từ chối.'),
      ('MSG-39-09', 'Bạn không còn trong nhóm Đi Đâu Đó.'),
      ('MSG-39-10', 'Nhóm Đi Đâu Đó đã giải tán.'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tapRoute(tester, type, '/groups', body);
      final app = await open(tester);

      await tapAndAdvance(tester, find.text(body));

      expect(app.path, '/groups', reason: type);
    }
  });

  testWidgets('AT-11 (APP-39): "Đọc hết" đánh dấu đã đọc mọi thông báo, nút ẩn', (tester) async {
    await open(tester);

    await tapAndAdvance(tester, find.text('Đọc hết'));

    verify(api.markAllRead).called(1);
    expect(_dots(tester), 0);
    expect(find.text('Đọc hết'), findsNothing);
  });

  testWidgets('AT-12 (APP-39): tất cả đã đọc thì không có nút "Đọc hết"', (tester) async {
    when(() => api.list())
        .thenAnswer((_) async => _list([_n(1, 'MSG-26-01', 'Huy hiệu mới.', read: true)]));
    await open(tester);

    expect(find.text('Đọc hết'), findsNothing);
  });

  testWidgets('AT-15 (APP-39): cuộn tới cuối thì tải thêm đoạn cũ hơn', (tester) async {
    when(() => api.list()).thenAnswer(
      (_) async => _list([
        for (var i = 30; i >= 1; i--) _n(i, 'MSG-26-01', 'Thông báo $i', read: true),
      ], hasMore: true),
    );
    when(() => api.list(before: 1))
        .thenAnswer((_) async => _list([_n(0, 'MSG-26-01', 'Thông báo cũ nhất', read: true)]));
    await open(tester);

    await tester.scrollUntilVisible(
      find.text('Thông báo cũ nhất'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await advance(tester);

    verify(() => api.list(before: 1)).called(1);
    expect(find.text('Thông báo cũ nhất'), findsOneWidget);
  });

  testWidgets('AT-16 (APP-39): mất mạng thì banner MSG-47-01, danh sách rỗng', (tester) async {
    when(() => api.list()).thenThrow(offline());
    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('Hôm nay'), findsNothing);
  });

  testWidgets('AT-17 (APP-39): máy chủ lỗi thì banner MSG-47-08, danh sách rỗng', (tester) async {
    when(() => api.list()).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    expect(app.banner, ErrorBanner.server);
    expect(find.text('Hôm nay'), findsNothing);
  });
}
