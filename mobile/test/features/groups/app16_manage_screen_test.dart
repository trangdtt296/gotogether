import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/screens/app16_manage_screen.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:mocktail/mocktail.dart';

import 'group_test_app.dart';

const _me = ManagedMember(userId: 1, name: 'Minh Anh', leader: true, me: true);
const _other = ManagedMember(userId: 2, name: 'Gia Hân', leader: false, me: false);

GroupManage _manage({
  bool leader = true,
  List<ManagedMember>? members,
  List<JoinRequestItem> requests = const [],
}) => GroupManage(
  id: 7,
  name: 'Nhóm C',
  maxMembers: 10,
  leader: leader,
  members: members ?? const [_me, _other],
  requests: requests,
);

final _request = JoinRequestItem(
  id: 30,
  name: 'Hoàng Nam',
  requestedAt: DateTime.now(),
  wasRemovedBefore: false,
);

void main() {
  late MockGroupsApi api;

  setUpAll(() => registerFallbackValue(const SuccessorRequest()));

  setUp(() {
    api = MockGroupsApi();
    when(() => api.getManage(7)).thenAnswer((_) async => _manage());
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openGroupApp(
    tester,
    api: api,
    location: '/groups/7/manage',
    screens: {'/groups/:id/manage': const App16ManageScreen(groupId: 7)},
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await advance(tester);
  }

  testWidgets('AT-01 (APP-16): thành viên thường chỉ xem, không có thao tác của trưởng nhóm', (
    tester,
  ) async {
    when(() => api.getManage(7)).thenAnswer(
      (_) async => _manage(
        leader: false,
        members: const [
          ManagedMember(userId: 2, name: 'Gia Hân', leader: true, me: false),
          ManagedMember(userId: 1, name: 'Minh Anh', leader: false, me: true),
        ],
      ),
    );

    await open(tester);

    expect(find.text('Nhóm C'), findsOneWidget);
    expect(find.text('•••'), findsNothing);
    expect(find.text('Đổi'), findsNothing);
    expect(find.textContaining('Yêu cầu chờ duyệt'), findsNothing);
    expect(find.text('Giải tán nhóm'), findsNothing);
  });

  testWidgets('AT-03 (APP-16): duyệt khi nhóm đủ người thì hiện MSG-16-11, yêu cầu còn nguyên', (
    tester,
  ) async {
    when(() => api.getManage(7)).thenAnswer((_) async => _manage(requests: [_request]));
    when(() => api.approveRequest(7, 30)).thenThrow(problem(409, MsgCode.MSG_16_11));
    await open(tester);

    await tap(tester, find.text('Duyệt'));

    expect(find.text('Đã hiểu'), findsOneWidget);
    await tap(tester, find.text('Đã hiểu'));
    expect(find.text('Hoàng Nam'), findsOneWidget);
  });

  testWidgets('AT-04 (APP-16): từ chối thì yêu cầu biến mất và hiện MSG-16-09', (tester) async {
    var pending = [_request];
    when(() => api.getManage(7)).thenAnswer((_) async => _manage(requests: pending));
    when(() => api.rejectRequest(7, 30)).thenAnswer((_) async => pending = []);
    await open(tester);

    await tap(tester, find.text('Từ chối'));

    expect(find.text('Hoàng Nam'), findsNothing);
    expect(toasts(), [msgBody(MsgCode.MSG_16_09)]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-05 (APP-16): chưa chọn người kế nhiệm thì nút chuyển quyền và rời nhóm bị khóa', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text('Rời nhóm'));

    final confirm = msgInfo(MsgCode.MSG_16_07).buttonLabels.last;
    expect(tester.widget<GtButton>(find.widgetWithText(GtButton, confirm)).onPressed, isNull);
    verifyNever(() => api.leaveGroup(any(), any()));
  });

  testWidgets('AT-06 (APP-16): chọn người kế nhiệm thì rời nhóm, về APP-11, hiện MSG-16-13', (
    tester,
  ) async {
    when(() => api.leaveGroup(7, any())).thenAnswer((_) async {});
    final app = await openGroupApp(
      tester,
      api: api,
      location: '/groups/7/manage',
      screens: {'/groups/:id/manage': const App16ManageScreen(groupId: 7)},
      overrides: [meOverviewProvider.overrideWith((ref) => throw StateError('không dùng'))],
    );
    await tap(tester, find.text('Rời nhóm'));
    await tap(tester, find.byType(GtRadio<int>));

    await tap(tester, find.text(msgInfo(MsgCode.MSG_16_07).buttonLabels.last));

    final sent = verify(() => api.leaveGroup(7, captureAny())).captured.single as SuccessorRequest;
    expect(sent.userId, 2);
    expect(app.path, '/groups');
    expect(toasts(), [
      msgBody(MsgCode.MSG_16_13, {'tên': 'Gia Hân', 'tên nhóm': 'Nhóm C'}),
    ]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-07 (APP-16): trưởng nhóm là người cuối rời nhóm thì xác nhận MSG-16-05 rồi '
      'giải tán', (tester) async {
    when(() => api.getManage(7)).thenAnswer((_) async => _manage(members: const [_me]));
    when(() => api.dissolveGroup(7)).thenAnswer((_) async {});
    final app = await open(tester);

    await tap(tester, find.text('Rời nhóm'));
    expect(find.text(msgInfo(MsgCode.MSG_16_05).title), findsOneWidget);
    await tap(tester, find.text(msgInfo(MsgCode.MSG_16_05).buttonLabels.last).last);

    verify(() => api.dissolveGroup(7)).called(1);
    expect(app.path, '/groups');
  });

  testWidgets('AT-08 (APP-16): xóa người vừa rời thì hiện MSG-16-08 và tải lại danh sách', (
    tester,
  ) async {
    var members = const [_me, _other];
    when(() => api.getManage(7)).thenAnswer((_) async => _manage(members: members));
    when(() => api.removeMember(7, 2)).thenAnswer((_) async {
      members = const [_me];
      throw problem(409, MsgCode.MSG_16_08);
    });
    await open(tester);

    await tap(tester, find.text('•••'));
    await tap(tester, find.text('Xóa khỏi nhóm'));
    await tap(tester, find.text(msgInfo(MsgCode.MSG_16_04).buttonLabels.last).last);

    expect(toasts(), [msgInfo(MsgCode.MSG_16_08).body]);
    expect(find.text('Gia Hân'), findsNothing);
    GtToasts.instance.clear();
  });
}
