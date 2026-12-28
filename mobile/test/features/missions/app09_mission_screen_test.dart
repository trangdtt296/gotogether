import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/missions/data/missions_api.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:gotogether/features/missions/presentation/controllers/app09_mission_controller.dart';
import 'package:gotogether/features/missions/presentation/screens/app09_mission_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Api extends Mock implements MissionsApi;

const _env = AppEnv(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
);

const _group = MissionGroup(id: 3, name: 'Team Bánh Mì');

MissionDetail _mission(
  MissionGroupStatus status, {
  MissionGroup? group = _group,
  DateTime? completedAt,
}) => MissionDetail(
  id: 5,
  cityId: 1,
  cityName: 'Hà Nội',
  title: 'Ăn phở sáng',
  description: 'Cả nhóm ăn một bát phở trước 9 giờ.',
  difficulty: GtDifficulty.medium,
  points: 2,
  singlePoint: false,
  // 23:59 Chủ nhật 27/12 giờ Việt Nam
  deadline: DateTime.utc(2026, 12, 27, 16, 59),
  groupStatus: status,
  group: group,
  completedAt: completedAt,
);

void main() {
  late _Api api;

  setUp(() => api = _Api());

  Future<ScreenTestApp> open(WidgetTester tester, [MissionDetail? mission]) {
    if (mission != null) when(() => api.getMission(5)).thenAnswer((_) async => mission);
    return openScreenApp(
      tester,
      location: '/missions/5',
      screens: {'/missions/:id': const App09MissionScreen(missionId: 5)},
      overrides: [
        missionsApiProvider.overrideWithValue(api),
        appEnvProvider.overrideWithValue(_env),
      ],
    );
  }

  testWidgets('AT-01 (APP-09): đủ thông tin, "Làm nhiệm vụ" mở APP-17', (tester) async {
    final app = await open(tester, _mission(MissionGroupStatus.ready));

    expect(find.textContaining('+2 điểm'), findsOneWidget);
    expect(find.text('Ăn phở sáng'), findsOneWidget);
    expect(find.text('Cả nhóm ăn một bát phở trước 9 giờ.'), findsOneWidget);
    expect(find.text('23:59 Chủ nhật, 27/12'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Làm nhiệm vụ'));
    expect(app.path, '/missions/5/checkin');
  });

  testWidgets('AT-02 (APP-09): một điểm có ghim, vùng check-in, bán kính, "Chỉ đường"', (
    tester,
  ) async {
    final links = FakeUrlLauncher();
    UrlLauncherPlatform.instance = links;
    await open(
      tester,
      _mission(MissionGroupStatus.ready).copyWith(
        singlePoint: true,
        latitude: 21.03,
        longitude: 105.85,
        radiusM: 100,
        address: 'Phở Thìn, Lò Đúc',
      ),
    );

    expect(find.byType(CircleLayer), findsOneWidget);
    expect(find.byType(MarkerLayer), findsOneWidget);
    expect(find.text('Trong 100 m quanh ghim trên bản đồ'), findsOneWidget);
    await tapAndAdvance(
      tester,
      find.byWidgetPredicate((w) => w is GtIconTile && w.icon == GtIconName.directions),
    );
    expect(Uri.decodeFull(links.opened.single), contains('21.03'));
    expect(Uri.decodeFull(links.opened.single), contains('105.85'));
  });

  testWidgets('AT-03 (APP-09): nhiệm vụ tự do ghi "Bất kỳ đâu", không có "Chỉ đường"', (
    tester,
  ) async {
    await open(tester, _mission(MissionGroupStatus.ready));

    expect(find.text('Bất kỳ đâu ở Hà Nội'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is GtIconTile && w.icon == GtIconName.directions),
      findsNothing,
    );
  });

  testWidgets('AT-04 (APP-09): chưa có nhóm thì có 2 nút mở APP-12, APP-14', (tester) async {
    final app = await open(tester, _mission(MissionGroupStatus.noGroup, group: null));
    expect(find.text('Làm nhiệm vụ'), findsNothing);

    await tapAndAdvance(tester, find.text('Tạo nhóm'));
    expect(app.path, '/groups/new');
    app.router.pop();
    await advance(tester);

    await tapAndAdvance(tester, find.text('Nhập mã nhóm'));
    expect(app.path, '/join');
  });

  testWidgets('AT-05 (APP-09): nhóm 1 người thì hiện MSG-09-05, "Mời thêm bạn" mở APP-13', (
    tester,
  ) async {
    final app = await open(tester, _mission(MissionGroupStatus.needMembers));
    expect(find.text(msgBody(MsgCode.MSG_09_05)), findsOneWidget);
    expect(find.text('Làm nhiệm vụ'), findsNothing);

    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_09_05).buttons));

    expect(app.path, '/groups/3/invite');
  });

  testWidgets('AT-06 (APP-09): đang chờ duyệt thì nút chính bị khóa', (tester) async {
    await open(tester, _mission(MissionGroupStatus.pendingApproval, group: null));

    final button = find.widgetWithText(GtButton, 'Đang chờ trưởng nhóm duyệt');
    expect(tester.widget<GtButton>(button).onPressed, isNull);
  });

  testWidgets('AT-07 (APP-09): đã hoàn thành thì ghi giờ, "Xem tem" mở APP-23', (tester) async {
    final app = await open(
      tester,
      _mission(MissionGroupStatus.completed, completedAt: DateTime.utc(2026, 12, 20, 2, 5)),
    );
    expect(find.text('Team Bánh Mì đã hoàn thành lúc 09:05, 20/12'), findsOneWidget);

    await tapAndAdvance(tester, find.text('Xem tem'));

    expect(app.path, '/missions/5/stamp');
  });

  testWidgets('AT-08 (APP-09): quá hạn thì nút "Đã hết hạn" không bấm được', (tester) async {
    await open(tester, _mission(MissionGroupStatus.expired));

    final button = find.widgetWithText(GtButton, msgBody(MsgCode.MSG_09_02));
    expect(tester.widget<GtButton>(button).onPressed, isNull);
  });

  testWidgets('AT-09 (APP-09): nhiệm vụ đã gỡ thì hiện MSG-09-03 rồi về APP-07', (tester) async {
    when(() => api.getMission(5)).thenThrow(problem(404, MsgCode.MSG_09_03));
    final app = await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_09_03)), findsOneWidget);

    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_09_03).buttons));

    expect(app.path, '/home');
  });

  testWidgets('AT-10 (APP-09): mất mạng thì hiện banner MSG-47-01, nội dung để rỗng', (
    tester,
  ) async {
    when(() => api.getMission(5)).thenThrow(offline());

    await open(tester);

    expect(find.text(msgInfo(MsgCode.MSG_47_01).title), findsOneWidget);
    // Banner trải hết bề ngang, không bị bóp theo nút quay lại
    expect(tester.getSize(find.byType(GtNetworkBanner)).width, 400);
    expect(find.text('Ăn phở sáng'), findsNothing);
  });

  testWidgets(
    'AT-11 (APP-09): vừa hoàn thành rồi mở lại từ APP-20 / APP-23 thì hiện đã hoàn thành, '
    'không còn "Làm nhiệm vụ"',
    (tester) async {
      when(() => api.getMission(5)).thenAnswer((_) async => _mission(MissionGroupStatus.ready));
      final app = await openScreenApp(
        tester,
        location: '/done',
        screens: {
          // Như APP-20: giữ dữ liệu nhiệm vụ tải từ trước khi check-in
          '/done': Consumer(
            builder: (_, ref, _) => Text(ref.watch(app09MissionProvider(5)).value?.title ?? ''),
          ),
          '/missions/:id': const App09MissionScreen(missionId: 5),
        },
        overrides: [
          missionsApiProvider.overrideWithValue(api),
          appEnvProvider.overrideWithValue(_env),
        ],
      );
      final answer = Completer<MissionDetail>();
      when(() => api.getMission(5)).thenAnswer((_) => answer.future);

      unawaited(app.router.push('/missions/5'));
      await advance(tester);
      // Đang hỏi lại máy chủ: chưa cho bấm
      expect(tester.widget<GtButton>(find.byType(GtButton)).isLoading, isTrue);

      answer.complete(
        _mission(MissionGroupStatus.completed, completedAt: DateTime.utc(2026, 12, 28, 4, 20)),
      );
      await advance(tester);

      expect(find.text('Team Bánh Mì đã hoàn thành lúc 11:20, 28/12'), findsOneWidget);
      expect(find.text('Xem tem'), findsOneWidget);
      expect(find.text('Làm nhiệm vụ'), findsNothing);
    },
  );
}
