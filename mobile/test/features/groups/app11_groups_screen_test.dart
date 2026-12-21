import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/screens/app11_groups_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'group_test_app.dart';

MyGroup _group(int id, String name, {int? rank}) => MyGroup(
  id: id,
  name: name,
  cityId: id,
  cityName: 'Thành phố $id',
  memberCount: 3,
  leader: id == 1,
  weekCompletedCount: 1,
  seasonPoints: 5,
  rank: rank,
);

MyGroups _mine(List<MyGroup> groups) => MyGroups(minMembers: 2, maxMembers: 10, groups: groups);

void main() {
  late MockGroupsApi api;

  setUp(() => api = MockGroupsApi());

  Future<ScreenTestApp> open(WidgetTester tester) => openGroupApp(
    tester,
    api: api,
    location: '/groups',
    screens: {'/groups': const App11GroupsScreen()},
  );

  testWidgets('AT-01 (APP-11): thẻ theo đúng thứ tự máy chủ (hoạt động gần nhất), đủ thông tin', (
    tester,
  ) async {
    when(api.getMyGroups)
        .thenAnswer((_) async => _mine([_group(2, 'Nhóm B', rank: 4), _group(1, 'Nhóm A')]));

    await open(tester);

    expect(
      tester.getTopLeft(find.text('Nhóm B')).dy,
      lessThan(tester.getTopLeft(find.text('Nhóm A')).dy),
    );
    expect(find.textContaining('Thành phố 2'), findsOneWidget);
    expect(find.textContaining('3 thành viên'), findsNWidgets(2));
    expect(find.textContaining('trưởng nhóm'), findsOneWidget);
    expect(find.text('1/3'), findsNWidgets(2));
    expect(find.text('#4'), findsOneWidget);
  });

  testWidgets('AT-02 (APP-11): chưa có nhóm thì hiện trạng thái trống và 2 nút', (tester) async {
    when(api.getMyGroups).thenAnswer((_) async => _mine([]));

    await open(tester);

    expect(find.text('Bạn chưa có nhóm nào'), findsOneWidget);
    expect(find.text('Tạo nhóm'), findsOneWidget);
    expect(find.text('Nhập mã nhóm'), findsOneWidget);
  });

  testWidgets('AT-03 (APP-11): nhóm chưa có điểm thì ô hạng hiện “–”', (tester) async {
    when(api.getMyGroups).thenAnswer((_) async => _mine([_group(1, 'Nhóm A')]));

    await open(tester);

    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('AT-04 (APP-11): mất mạng thì banner và danh sách rỗng; có mạng kéo xuống tải được', (
    tester,
  ) async {
    when(api.getMyGroups).thenThrow(offline());
    final app = await open(tester);
    expect(app.banner, ErrorBanner.network);
    expect(find.text('Nhóm A'), findsNothing);

    when(api.getMyGroups).thenAnswer((_) async => _mine([_group(1, 'Nhóm A')]));
    await tester.fling(find.byType(ListView), const Offset(0, 500), 1000);
    await advance(tester);

    expect(find.text('Nhóm A'), findsOneWidget);
    expect(app.banner, isNull);
  });
}
