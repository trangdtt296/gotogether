import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/screens/app11_groups_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app12_create_group_screen.dart';
import 'package:gotogether/features/groups/presentation/screens/app13_invite_screen.dart';
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'group_test_app.dart';

class _ProfileApi extends Mock implements ProfileApi;

class _Picker extends Mock implements AvatarPicker;

/// PNG 1×1 để màn hình dựng được ảnh xem trước.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

const _options = CreateGroupOptions(
  minMembers: 2,
  maxMembers: 10,
  freeCities: [FreeCity(id: 2, name: 'TP.HCM')],
  occupiedCities: [OccupiedCity(id: 1, name: 'Hà Nội', groupId: 1, groupName: 'Nhóm A')],
);

void main() {
  late MockGroupsApi api;
  late _Picker picker;

  setUpAll(() {
    registerFallbackValue(const CreateGroupRequest(name: '', cityId: 0));
    registerFallbackValue(AvatarSource.gallery);
    registerFallbackValue(MultipartFile.fromBytes(const []));
  });

  setUp(() {
    api = MockGroupsApi();
    picker = _Picker();
    when(api.getCreateOptions).thenAnswer((_) async => _options);
    when(() => api.createGroup(any())).thenAnswer(
      (_) async => const CreatedGroup(id: 7, name: 'Nhóm C', cityId: 2, inviteCode: 'ABC234'),
    );
  });

  Future<ScreenTestApp> open(WidgetTester tester) async {
    final profile = _ProfileApi();
    when(profile.getProfile).thenThrow(offline());
    final app = await openGroupApp(
      tester,
      api: api,
      location: '/groups',
      screens: {'/groups/new': const App12CreateGroupScreen()},
      overrides: [
        profileApiProvider.overrideWithValue(profile),
        avatarPickerProvider.overrideWithValue(picker),
      ],
    );
    unawaited(app.router.push('/groups/new'));
    await advance(tester);
    return app;
  }

  Future<void> create(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.tap(find.widgetWithText(GtButton, 'Tạo nhóm'));
    await advance(tester);
  }

  testWidgets('AT-01 (APP-12): chỉ liệt kê thành phố chưa có nhóm', (tester) async {
    await open(tester);

    expect(find.text('TP.HCM'), findsOneWidget);
    expect(find.text('Hà Nội'), findsNothing);
  });

  testWidgets('AT-02 (APP-12): tên 1 ký tự thì báo MSG-12-02, không gửi', (tester) async {
    await open(tester);

    await create(tester, '  a ');

    expect(find.text(msgBody(MsgCode.MSG_12_02)), findsOneWidget);
    verifyNever(() => api.createGroup(any()));
  });

  testWidgets('AT-03 (APP-12): máy chủ báo từ cấm thì hiện MSG-12-03 dưới ô tên', (tester) async {
    when(() => api.createGroup(any())).thenThrow(problem(422, MsgCode.MSG_12_03));
    final app = await open(tester);

    await create(tester, 'Tên cấm');

    expect(find.text(msgBody(MsgCode.MSG_12_03)), findsOneWidget);
    expect(app.path, '/groups/new');
  });

  testWidgets('AT-04 (APP-12): tạo hợp lệ thì mở APP-13 của nhóm mới', (tester) async {
    final app = await open(tester);

    await create(tester, 'Nhóm C');

    expect(app.path, '/groups/7/invite');
  });

  testWidgets('AT-03 (APP-13): mở ngay sau APP-12, bấm "Xong" sang APP-15, quay lại không về '
      'APP-13', (tester) async {
    when(() => api.getInvite(7)).thenAnswer(
      (_) async => const GroupInvite(
        id: 7,
        name: 'Nhóm C',
        memberCount: 1,
        maxMembers: 10,
        leader: true,
        inviteCode: 'ABC234',
      ),
    );
    final profile = _ProfileApi();
    when(profile.getProfile).thenThrow(offline());
    final app = await openGroupApp(
      tester,
      api: api,
      location: '/groups',
      screens: {
        '/groups/new': const App12CreateGroupScreen(),
        '/groups/:id/invite': const App13InviteScreen(groupId: 7),
      },
      overrides: [profileApiProvider.overrideWithValue(profile)],
    );
    unawaited(app.router.push('/groups/new'));
    await advance(tester);
    await create(tester, 'Nhóm C');

    await tester.tap(find.text('Xong'));
    await advance(tester);
    expect(app.path, '/groups/7');

    app.router.pop();
    await advance(tester);
    expect(app.path, '/groups');
  });

  testWidgets('AT-05 (APP-12): tải ảnh lỗi thì vẫn tạo nhóm không kèm ảnh, hiện MSG-12-08', (
    tester,
  ) async {
    when(() => picker.pick(any())).thenAnswer((_) async => AvatarPicked(_png));
    when(() => api.uploadGroupAvatar(any())).thenThrow(offline());
    final app = await open(tester);
    await tester.tap(find.text('Thêm ảnh nhóm (không bắt buộc)'));
    await advance(tester);
    await tester.tap(find.text('Chọn từ thư viện'));
    await advance(tester);

    await create(tester, 'Nhóm C');

    final request =
        verify(() => api.createGroup(captureAny())).captured.single as CreateGroupRequest;
    expect(request.avatarKey, isNull);
    expect(toasts(), contains(msgBody(MsgCode.MSG_12_08)));
    expect(app.path, '/groups/7/invite');
    GtToasts.instance.clear();
  });

  testWidgets('AT-06 (APP-12): đã nhập tên mà bấm quay lại thì hỏi MSG-12-05', (tester) async {
    final app = await open(tester);
    await tester.enterText(find.byType(TextField), 'Nhóm C');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await advance(tester);

    expect(find.text(msgInfo(MsgCode.MSG_12_05).title), findsOneWidget);
    expect(app.path, '/groups/new');
  });

  testWidgets('AT-07 (APP-12): đã có nhóm ở mọi thành phố thì chỉ hiện toast MSG-12-11', (
    tester,
  ) async {
    when(api.getMyGroups).thenAnswer(
      (_) async => const MyGroups(
        minMembers: 2,
        maxMembers: 10,
        groups: [
          MyGroup(
            id: 1,
            name: 'Nhóm A',
            cityId: 1,
            cityName: 'Hà Nội',
            memberCount: 2,
            leader: false,
            weekCompletedCount: 0,
            seasonPoints: 0,
          ),
        ],
      ),
    );
    when(api.getCreateOptions).thenAnswer((_) async => _options.copyWith(freeCities: []));
    final app = await openGroupApp(
      tester,
      api: api,
      location: '/groups',
      screens: {'/groups': const App11GroupsScreen()},
    );

    await tester.tap(find.byTooltip('Thêm nhóm'));
    await advance(tester);
    await tester.tap(find.text('Tạo nhóm'));
    await advance(tester);

    expect(toasts().single, contains(msgInfo(MsgCode.MSG_12_11).title));
    expect(app.path, '/groups');
    GtToasts.instance.clear();
  });
}
