import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/screens/app15_group_screen.dart';
import 'package:mocktail/mocktail.dart';

import 'group_test_app.dart';

GroupDetail _detail(List<GroupMember> members) => GroupDetail(
  id: 7,
  name: 'Nhóm C',
  cityId: 1,
  cityName: 'Hà Nội',
  minMembers: 2,
  maxMembers: 10,
  leader: false,
  weekCompletedCount: 1,
  seasonPoints: 5,
  members: members,
);

const _leader = GroupMember(name: 'Gia Hân', leader: true, me: false);
const _me = GroupMember(name: 'Minh Anh', leader: false, me: true);
const _other = GroupMember(name: 'Hoàng Nam', leader: false, me: false);

void main() {
  late MockGroupsApi api;

  setUp(() => api = MockGroupsApi());

  Future<ScreenTestApp> open(WidgetTester tester) => openGroupApp(
    tester,
    api: api,
    location: '/groups/7',
    screens: {'/groups/:id': const App15GroupScreen(groupId: 7)},
  );

  testWidgets('AT-01 (APP-15): trưởng nhóm đứng đầu, có nhãn; người xem có "(bạn)"', (
    tester,
  ) async {
    when(() => api.getDetail(7)).thenAnswer((_) async => _detail([_leader, _me, _other]));

    await open(tester);

    double top(String name) => tester.getTopLeft(find.textContaining(name)).dy;
    expect(top('Gia Hân'), lessThan(top('Minh Anh')));
    expect(top('Minh Anh'), lessThan(top('Hoàng Nam')));
    expect(find.textContaining('Trưởng nhóm'), findsOneWidget);
    expect(find.textContaining('(bạn)'), findsOneWidget);
  });

  testWidgets('AT-02 (APP-15): nhóm 1 người thì thẻ mời thay 3 ô số, "Mời bạn" mở APP-13', (
    tester,
  ) async {
    when(() => api.getDetail(7)).thenAnswer((_) async => _detail([_me]));
    final app = await open(tester);
    expect(find.text('Mời thêm ít nhất 1 bạn'), findsOneWidget);
    expect(find.text('Điểm mùa'), findsNothing);

    await tester.tap(find.text('Mời bạn'));
    await advance(tester);

    expect(app.path, '/groups/7/invite');
  });

  testWidgets('AT-03 (APP-15): không còn trong nhóm thì hiện MSG-15-01 rồi về APP-11', (
    tester,
  ) async {
    when(() => api.getDetail(7)).thenThrow(problem(404, MsgCode.MSG_15_01));
    final app = await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_15_01)), findsOneWidget);

    await tester.tap(find.text('Đã hiểu'));
    await advance(tester);

    expect(app.path, '/groups');
  });

  testWidgets('AT-04 (APP-15): mất mạng thì hiện banner MSG-47-01, nội dung để rỗng', (
    tester,
  ) async {
    when(() => api.getDetail(7)).thenThrow(offline());

    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('Nhóm C'), findsNothing);
  });
}
