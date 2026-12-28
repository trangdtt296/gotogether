import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/leaderboard/data/leaderboard_api.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:gotogether/features/leaderboard/presentation/screens/app27_leaderboard_screen.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements LeaderboardApi;

LeaderboardEntry _entry(int rank) =>
    LeaderboardEntry(groupId: rank, name: 'Nhóm $rank', points: 100 - rank, rank: rank);

LeaderboardData _board({
  int cityId = 1,
  int seasonId = 2,
  int entries = 5,
  bool settling = false,
  LeaderboardEntry? mine,
}) => LeaderboardData(
  cityId: cityId,
  cities: const [
    LeaderboardOption(id: 1, name: 'Hà Nội'),
    LeaderboardOption(id: 2, name: 'Đà Nẵng'),
  ],
  seasons: const [
    LeaderboardOption(id: 2, name: 'Mùa 2'),
    LeaderboardOption(id: 1, name: 'Mùa 1'),
  ],
  seasonId: seasonId,
  settling: settling,
  entries: [for (var i = 1; i <= entries; i++) _entry(i)],
  mine: mine,
);

void main() {
  late _Api api;

  setUp(() => api = _Api());

  void serve(LeaderboardData data) => when(
    () => api.getLeaderboard(
      cityId: any(named: 'cityId'),
      seasonId: any(named: 'seasonId'),
    ),
  ).thenAnswer((_) async => data);

  String? openedSeason;

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/leaderboard',
    screens: {'/leaderboard': const App27LeaderboardScreen()},
    overrides: [leaderboardApiProvider.overrideWithValue(api)],
    routes: [
      GoRoute(
        path: '/leaderboard/groups/:groupId',
        builder: (_, state) {
          openedSeason = state.uri.queryParameters['season'];
          return const SizedBox();
        },
      ),
    ],
  );

  testWidgets('AT-01 (APP-27): bục top 3, danh sách từ hạng 4, thanh ghim nhóm mình', (
    tester,
  ) async {
    serve(_board(mine: _entry(5)));

    await open(tester);

    for (var i = 1; i <= 3; i++) {
      expect(find.bySemanticsLabel('Hạng $i, Nhóm $i, ${100 - i} điểm'), findsOneWidget);
    }
    expect(find.text('Nhóm 4'), findsOneWidget);
    // Trong danh sách và ở thanh ghim
    expect(find.text('Nhóm 5'), findsNWidgets(2));
  });

  testWidgets('AT-03 (APP-27): nhóm ngoài top 100 vẫn hiện đúng hạng ở thanh ghim', (tester) async {
    serve(_board(mine: _entry(150).copyWith(points: 1)));

    await open(tester);

    expect(find.text('150'), findsOneWidget);
    expect(find.text('Nhóm 150'), findsOneWidget);
  });

  testWidgets('AT-04 (APP-27): chưa có nhóm thì không có thanh ghim, không mời tạo nhóm', (
    tester,
  ) async {
    serve(_board());

    await open(tester);

    expect(find.text('Nhóm 4'), findsOneWidget);
    expect(find.bySemanticsLabel('Nhóm của bạn'), findsNothing);
    expect(find.textContaining('Tạo nhóm'), findsNothing);
  });

  testWidgets('AT-05 (APP-27): đổi thành phố, mùa thì bảng đổi theo', (tester) async {
    serve(_board());
    await open(tester);

    await tapAndAdvance(tester, find.text('Mùa 2'));
    await tapAndAdvance(tester, find.text('Mùa 1').last);
    verify(() => api.getLeaderboard(cityId: 1, seasonId: 1)).called(1);
    await tapAndAdvance(tester, find.text('Hà Nội'));
    await tapAndAdvance(tester, find.text('Đà Nẵng').last);

    verify(() => api.getLeaderboard(cityId: 2)).called(1);
  });

  testWidgets('AT-06 (APP-27): mùa đã hết, chưa chốt thì có nhãn MSG-27-02', (tester) async {
    serve(_board(settling: true));

    await open(tester);

    expect(find.text(fillMsgParams(msgBody(MsgCode.MSG_27_02), {'x': '2'})), findsOneWidget);
  });

  testWidgets('AT-08 (APP-27): bấm một nhóm mở APP-28 theo mùa đang chọn', (tester) async {
    serve(_board());
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Nhóm 4'));

    expect(app.path, '/leaderboard/groups/4');
    expect(openedSeason, '2');
  });

  testWidgets('AT-09 (APP-27): chưa có nhóm ghi điểm thì không có bục, hiện khối trống', (
    tester,
  ) async {
    serve(_board(entries: 0));

    await open(tester);

    expect(find.text('Chưa có nhóm nào ghi điểm ở Hà Nội mùa này.'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Hạng ')), findsNothing);
  });

  for (final count in [1, 2]) {
    testWidgets('AT-11 (APP-27): mới có $count nhóm vẫn đủ 3 bục, bục trống không có tên', (
      tester,
    ) async {
      serve(_board(entries: count));

      await open(tester);

      for (var i = 1; i <= 3; i++) {
        expect(find.text('$i'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            i <= count ? 'Hạng $i, Nhóm $i, ${100 - i} điểm' : 'Hạng $i, chưa có nhóm',
          ),
          findsOneWidget,
        );
      }
      expect(find.textContaining(' điểm'), findsNWidgets(count));
      // Hạng 1 ở giữa: hạng 2 bên trái, hạng 3 bên phải
      final x = [for (var i = 1; i <= 3; i++) tester.getCenter(find.text('$i')).dx];
      expect(x[1] < x[0] && x[0] < x[2], isTrue);
      // Bục trống không bấm được
      await tapAndAdvance(tester, find.text('3'));
      expect(find.byType(App27LeaderboardScreen), findsOneWidget);
    });
  }

  testWidgets('AT-10 (APP-27): mất mạng thì banner MSG-47-01; "Thử lại" tải được', (tester) async {
    when(
      () => api.getLeaderboard(
        cityId: any(named: 'cityId'),
        seasonId: any(named: 'seasonId'),
      ),
    ).thenThrow(offline());
    final app = await open(tester);
    expect(app.banner, ErrorBanner.network);
    expect(find.text('Nhóm 1'), findsNothing);

    serve(_board());
    await app.container.read(systemOverlayControllerProvider).retryAction!();
    await advance(tester);

    expect(find.text('Nhóm 4'), findsOneWidget);
  });
}
