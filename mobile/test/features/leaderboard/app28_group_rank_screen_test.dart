import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/leaderboard/data/leaderboard_api.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:gotogether/features/leaderboard/presentation/screens/app28_group_rank_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements LeaderboardApi;

GroupRankData _rank({bool mine = false, int points = 5}) => GroupRankData(
  groupId: 7,
  name: 'Nhóm C',
  memberCount: 3,
  cityName: 'Hà Nội',
  points: points,
  stampCount: points == 0 ? 0 : 2,
  rank: points == 0 ? null : 8,
  mine: mine,
  seasonId: 2,
  seasonName: 'Mùa 2',
  currentWeekNo: 2,
  weeks: [
    GroupRankWeek(weekNo: 1, points: points),
    const GroupRankWeek(weekNo: 2, points: 0),
    const GroupRankWeek(weekNo: 3),
  ],
  scoring: const ScoringRule(easy: 1, medium: 2, hard: 3),
);

void main() {
  late _Api api;

  setUp(() => api = _Api());

  void serve(GroupRankData data) =>
      when(() => api.getGroupRank(7, seasonId: 2)).thenAnswer((_) async => data);

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/rank',
    screens: {'/rank': const App28GroupRankScreen(groupId: 7, seasonId: 2)},
    overrides: [leaderboardApiProvider.overrideWithValue(api)],
  );

  testWidgets('AT-01 (APP-28): thông tin nhóm, 3 ô số, biểu đồ, cách tính; không có thành viên', (
    tester,
  ) async {
    serve(_rank());

    await open(tester);

    expect(find.text('Nhóm C'), findsOneWidget);
    expect(find.text('3 thành viên, Hà Nội'), findsOneWidget);
    expect(find.text('#8'), findsOneWidget);
    expect(find.textContaining('Cách tính'), findsOneWidget);
    expect(find.byType(GtAvatar), findsNothing);
  });

  testWidgets('AT-02 (APP-28): đủ các tuần, tuần chưa tới để trống', (tester) async {
    serve(_rank());

    await open(tester);

    expect(find.bySemanticsLabel('Tuần 1, 5 điểm'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuần 2, 0 điểm'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuần 3, chưa tới'), findsOneWidget);
  });

  testWidgets('AT-03 (APP-28): nhóm của mình có "Xem nhóm" mở APP-15, nhóm khác không có', (
    tester,
  ) async {
    serve(_rank());
    await open(tester);
    expect(find.text('Xem nhóm'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    serve(_rank(mine: true));
    final app = await open(tester);
    await tapAndAdvance(tester, find.text('Xem nhóm'));

    expect(app.path, '/groups/7');
  });

  testWidgets('AT-04 (APP-28): chưa có điểm thì biểu đồ 0 và ghi chưa hoàn thành', (tester) async {
    serve(_rank(points: 0));

    await open(tester);

    expect(find.text('Chưa có nhiệm vụ nào hoàn thành trong mùa này.'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuần 1, 0 điểm'), findsOneWidget);
  });

  testWidgets('AT-05 (APP-28): mất mạng thì banner MSG-47-01, nội dung để rỗng', (tester) async {
    when(() => api.getGroupRank(7, seasonId: 2)).thenThrow(offline());

    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('Nhóm C'), findsNothing);
  });

  group('BR-02 (APP-28): biểu đồ mùa dài', () {
    GroupRankData season({int? current}) => _rank().copyWith(
      currentWeekNo: current,
      weeks: [for (var i = 1; i <= 52; i++) GroupRankWeek(weekNo: i, points: i % 3)],
    );

    ScrollController chart(WidgetTester tester) => tester
        .widgetList<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .singleWhere((s) => s.scrollDirection == Axis.horizontal)
        .controller!;

    void expectWeekVisible(WidgetTester tester, int week) {
      final box = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
        ),
      );
      final x = tester.getCenter(find.text('T$week')).dx;
      expect(x, inInclusiveRange(box.left, box.right));
    }

    testWidgets('mở ra ở tuần hiện tại; mùa đã xong thì ở tuần cuối', (tester) async {
      serve(season(current: 20));
      await open(tester);
      expectWeekVisible(tester, 20);

      await tester.pumpWidget(const SizedBox());
      serve(season());
      await open(tester);
      expectWeekVisible(tester, 52);
      expect(chart(tester).offset, chart(tester).position.maxScrollExtent);
    });

    testWidgets('dựng lại giữ nguyên bộ điều khiển và chỗ đang cuộn; đóng màn thì giải phóng', (
      tester,
    ) async {
      serve(season(current: 20));
      await open(tester);
      final before = chart(tester)..jumpTo(0);

      tester.element(find.byType(LayoutBuilder).last).markNeedsBuild();
      tester.renderObject(find.byType(LayoutBuilder).last).markNeedsLayout();
      await tester.pump();

      expect(chart(tester), same(before));
      expect(before.offset, 0);

      await tester.pumpWidget(const SizedBox());
      expect(() => before.addListener(() {}), throwsFlutterError);
    });

    testWidgets('xoay màn hình vẫn thấy tuần hiện tại', (tester) async {
      serve(season(current: 20));
      await open(tester);
      final before = chart(tester);
      final size = tester.view.physicalSize;
      addTearDown(tester.view.resetPhysicalSize);

      for (final next in [Size(size.height, size.width), size]) {
        tester.view.physicalSize = next;
        await tester.pump();
        await tester.pump();
        expect(chart(tester), same(before));
        expectWeekVisible(tester, 20);
      }
    });
  });
}
