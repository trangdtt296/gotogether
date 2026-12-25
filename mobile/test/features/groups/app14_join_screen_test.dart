import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/screens/app14_join_screen.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'group_test_app.dart';

class _Prefs extends LocalPrefsStorage {
  _Prefs() : super(const FlutterSecureStorage());

  @override
  Future<String> readOrCreateDeviceId() async => 'device-1';
}

const _preview = GroupPreview(
  id: 9,
  name: 'Nhóm Mới',
  memberCount: 3,
  cityId: 1,
  cityName: 'Hà Nội',
  leaderName: 'Hoàng Nam',
  alreadyMember: false,
  currentGroup: CurrentGroup(id: 7, name: 'Nhóm Cũ'),
);

GroupManage _old({bool leader = true, bool alone = false}) => GroupManage(
  id: 7,
  name: 'Nhóm Cũ',
  maxMembers: 10,
  leader: leader,
  members: [
    ManagedMember(userId: 1, name: 'Minh Anh', leader: leader, me: true),
    if (!alone) ManagedMember(userId: 2, name: 'Gia Hân', leader: !leader, me: false),
  ],
  requests: const [],
);

void main() {
  late MockGroupsApi api;

  setUpAll(() => registerFallbackValue(const JoinGroupRequest(code: '')));

  setUp(() {
    api = MockGroupsApi();
    when(() => api.previewJoin(any())).thenAnswer((_) async => _preview);
    when(() => api.requestJoin(any())).thenAnswer((_) async => _preview);
  });

  final pickTitle = msgInfo(MsgCode.MSG_16_07).title;
  final waitTitle = msgInfo(MsgCode.MSG_14_09).title;

  /// Tìm nhóm mới rồi đồng ý rời nhóm cũ ở MSG-14-07.
  Future<ScreenTestApp> agreeToLeave(WidgetTester tester) async {
    final app = await openGroupApp(
      tester,
      api: api,
      location: '/join',
      screens: {'/join': const App14JoinScreen()},
      overrides: [
        localPrefsStorageProvider.overrideWithValue(_Prefs()),
        meOverviewProvider.overrideWith((ref) => throw StateError('không dùng')),
      ],
    );
    await tester.enterText(find.byType(EditableText), 'ABC123');
    await tapAndAdvance(tester, find.text('Tìm nhóm'));
    await tapAndAdvance(tester, find.text('Gửi yêu cầu tham gia'));
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_14_07).buttonLabels.last));
    return app;
  }

  JoinGroupRequest sent() =>
      verify(() => api.requestJoin(captureAny())).captured.single as JoinGroupRequest;

  testWidgets('AT-02 (APP-14): trưởng nhóm cũ chọn người kế nhiệm rồi mới gửi yêu cầu', (
    tester,
  ) async {
    when(() => api.getManage(7)).thenAnswer((_) async => _old());
    await agreeToLeave(tester);

    expect(find.text(pickTitle), findsOneWidget);
    verifyNever(() => api.requestJoin(any()));
    await tapAndAdvance(tester, find.byType(GtRadio<int>));
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_16_07).buttonLabels.last));

    final body = sent();
    expect((body.leaveGroupId, body.successorId), (7, 2));
    expect(find.text(waitTitle), findsOneWidget);
    expect(toasts(), [
      msgBody(MsgCode.MSG_16_13, {'tên': 'Gia Hân', 'tên nhóm': 'Nhóm Cũ'}),
    ]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-03 (APP-14): hủy chọn người kế nhiệm thì vẫn ở nhóm cũ, không gửi yêu cầu', (
    tester,
  ) async {
    when(() => api.getManage(7)).thenAnswer((_) async => _old());
    await agreeToLeave(tester);

    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_16_07).buttonLabels.first));

    verifyNever(() => api.requestJoin(any()));
    expect(find.text(waitTitle), findsNothing);
  });

  for (final (name, group) in [
    ('thành viên thường', _old(leader: false)),
    ('người cuối cùng trong nhóm', _old(alone: true)),
  ]) {
    testWidgets('AT-04 (APP-14): $name không phải chọn người kế nhiệm', (tester) async {
      when(() => api.getManage(7)).thenAnswer((_) async => group);
      await agreeToLeave(tester);

      expect(find.text(pickTitle), findsNothing);
      expect(sent().successorId, isNull);
      expect(find.text(waitTitle), findsOneWidget);
    });
  }

  testWidgets('E5 (APP-14): mất mạng khi tải nhóm cũ thì hiện banner, không gửi yêu cầu', (
    tester,
  ) async {
    when(() => api.getManage(7)).thenThrow(offline());
    final app = await agreeToLeave(tester);

    expect(app.banner, ErrorBanner.network);
    verifyNever(() => api.requestJoin(any()));
  });
}
