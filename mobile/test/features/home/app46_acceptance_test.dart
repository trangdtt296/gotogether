// APP-46 AT-01 → AT-08: bảng chọn nhóm và việc đổi nhóm ở Trang chủ.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app07_home_controller.dart';
import 'package:gotogether/features/home/presentation/widgets/group_picker_sheet.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _GroupsApi extends Mock implements GroupsApi;

class _Analytics implements AnalyticsTracker {
  final events = <(String, Map<String, Object?>)>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) => events.add((event, params));
}

class _Repo implements HomeRepository {
  final chosen = <int>[];

  @override
  Future<HomeData> load() async => HomeData(
    displayName: 'Minh Anh',
    city: HomeCity(id: chosen.isEmpty ? 1 : chosen.last, name: 'Hà Nội'),
    groups: const [],
    maxMembers: 5,
    missions: const [],
    missionAreaStatus: MissionAreaStatus.noSeason,
    missionPoints: const HomeMissionPoints(easy: 1, medium: 2, hard: 3),
    weekPoints: 0,
    serverTime: DateTime.now(),
    unreadNotifications: 0,
  );

  @override
  Future<void> chooseCity(int cityId) async => chosen.add(cityId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MyGroup _group(int id, String name, String city, int done) => MyGroup(
  id: id,
  name: name,
  cityId: id,
  cityName: city,
  memberCount: 5,
  leader: false,
  weekCompletedCount: done,
  seasonPoints: 0,
);

MyGroups _mine(List<MyGroup> groups, {List<int> dissolved = const []}) =>
    MyGroups(minMembers: 2, maxMembers: 10, groups: groups, dissolvedGroupIds: dissolved);

void main() {
  late _GroupsApi api;
  late _Analytics analytics;
  late _Repo repo;
  var listCalls = 0;

  final hanoi = _group(1, 'Mây Lang Thang', 'Hà Nội', 2);
  final hcm = _group(2, 'Đi Là Chụp', 'TP. Hồ Chí Minh', 0);

  setUp(() {
    api = _GroupsApi();
    analytics = _Analytics();
    repo = _Repo();
    listCalls = 0;
    when(() => api.getMyGroups()).thenAnswer((_) async => _mine([hanoi, hcm]));
  });

  ProviderContainer container() {
    final c =
        ProviderContainer.test(
            retry: noProviderRetry,
            overrides: [
              groupsApiProvider.overrideWithValue(api),
              homeRepositoryProvider.overrideWithValue(repo),
              analyticsTrackerProvider.overrideWithValue(analytics),
            ],
          )
          // Màn hình thật luôn theo dõi vòng chờ khi đổi thành phố
          ..listen(homeSwitchingProvider, (_, _) {});
    return c;
  }

  Future<(List<MyGroup?>, ProviderContainer)> open(WidgetTester tester) async {
    final picks = <MyGroup?>[];
    final c = container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: GtTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    picks.add(await showGroupPickerSheet(context, selectedGroupId: 1)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return (picks, c);
  }

  testWidgets(
    'AT-01 (APP-46): mỗi dòng có tên nhóm, thành phố, tiến độ tuần, nhóm đang chọn có dấu tích, không có dòng tạo nhóm',
    (tester) async {
      await open(tester);

      expect(find.text('Chọn nhóm'), findsOneWidget);
      expect(find.text('Mây Lang Thang'), findsOneWidget);
      expect(find.text('Hà Nội · Tuần này 2/3'), findsOneWidget);
      expect(find.text('Đi Là Chụp'), findsOneWidget);
      expect(find.text('TP. Hồ Chí Minh · Tuần này 0/3'), findsOneWidget);
      expect(find.byType(GtGroupAvatar), findsNWidgets(2));
      final checks = find.byWidgetPredicate((w) => w is GtIcon && w.name == GtIconName.check);
      expect(checks, findsOneWidget);
      expect(find.textContaining('Tạo nhóm'), findsNothing);
      // BR-01: mỗi thành phố đúng 1 dòng
      expect(find.textContaining('Hà Nội ·'), findsOneWidget);
    },
  );

  testWidgets(
    'AT-02 (APP-46): bấm nhóm khác thì đóng bảng và Trang chủ đổi sang thành phố của nhóm, ghi group_switch',
    (tester) async {
      final (picks, c) = await open(tester);

      await tester.tap(find.text('Đi Là Chụp'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn nhóm'), findsNothing);
      final group = picks.single!;
      expect(group.id, 2);

      await c.read(app07HomeControllerProvider.future);
      await c.read(app07HomeControllerProvider.notifier).selectGroup(group);

      // BR-04: thành phố đang xem đổi theo nhóm
      expect(repo.chosen, [2]);
      expect(c.read(app07HomeControllerProvider).value!.city.id, 2);
      final event = analytics.events.firstWhere((e) => e.$1 == 'group_switch');
      expect(event.$2['fromCityId'], 1);
      expect(event.$2['toCityId'], 2);
    },
  );

  test('AT-03 (APP-46): nhóm đang chọn lưu trên máy qua thành phố, giữ nguyên sau khi mở lại app', () async {
    final c = container();
    await c.read(app07HomeControllerProvider.future);
    await c.read(app07HomeControllerProvider.notifier).selectGroup(hcm);

    // Lần mở app sau đọc lại thành phố đã lưu (HomeRepository.load) nên vẫn là nhóm TP. Hồ Chí Minh
    final reopened = container();
    final data = await reopened.read(app07HomeControllerProvider.future);
    expect(repo.chosen.last, 2);
    expect(data.city.id, 2);
  });

  testWidgets(
    'AT-04 (APP-46): vuốt xuống thì đóng bảng, giữ nhóm đang chọn, không ghi group_switch',
    (tester) async {
      final (picks, _) = await open(tester);

      await tester.drag(find.text('Chọn nhóm'), const Offset(0, 800));
      await tester.pumpAndSettle();

      expect(find.text('Chọn nhóm'), findsNothing);
      expect(picks.single, isNull);
      expect(repo.chosen, isEmpty);
      expect(analytics.events.where((e) => e.$1 == 'group_switch'), isEmpty);
    },
  );

  test('AT-05 (APP-46): chỉ có nhóm ở 1 thành phố thì không có nút Đổi nhóm', () {
    final data = HomeData(
      displayName: 'Minh Anh',
      city: const HomeCity(id: 1, name: 'Hà Nội'),
      groups: const [
        HomeGroup(
          id: 1,
          name: 'Mây Lang Thang',
          city: HomeCity(id: 1, name: 'Hà Nội'),
          memberCount: 5,
        ),
      ],
      selectedGroupId: 1,
      maxMembers: 5,
      missions: const [],
      missionAreaStatus: MissionAreaStatus.ready,
      missionPoints: const HomeMissionPoints(easy: 1, medium: 2, hard: 3),
      weekPoints: 0,
      serverTime: DateTime.now(),
      unreadNotifications: 0,
    );

    expect(data.canSwitchGroup, isFalse);
  });

  testWidgets('AT-06 (APP-46): mất mạng thì banner MSG-47-01 và danh sách rỗng', (tester) async {
    when(() => api.getMyGroups()).thenAnswer((_) async {
      throw const AppFailure(kind: FailureKind.network);
    });
    final (_, c) = await open(tester);

    expect(find.text('Mây Lang Thang'), findsNothing);
    expect(find.text('Đi Là Chụp'), findsNothing);
    final overlay = c.read(systemOverlayControllerProvider);
    expect(overlay.banner, ErrorBanner.network);
    expect(ErrorBanner.network.msgCode, MsgCode.MSG_47_01);
  });

  test('AT-07 (APP-46): nhóm đang chọn bị giải tán thì tự chuyển sang nhóm còn lại, MSG-46-01 có tên nhóm mới', () async {
    when(() => api.getMyGroups()).thenAnswer((_) async => _mine([hcm], dissolved: [1]));
    final c = container();
    await c.read(app07HomeControllerProvider.future);

    final next = await c.read(app07HomeControllerProvider.notifier).leaveDissolvedGroup(1);

    expect(next?.id, 2);
    expect(repo.chosen, [2]);
    expect(
      fillMsgParams(msgBody(MsgCode.MSG_46_01), {'tên nhóm': next!.name}),
      'Nhóm bạn đang xem đã giải tán. Mình chuyển sang Đi Là Chụp.',
    );
  });

  test(
    'AT-07 (APP-46): nhóm biến mất vì rời nhóm (không phải giải tán) thì không tự chuyển',
    () async {
      when(() => api.getMyGroups()).thenAnswer((_) async => _mine([hcm]));
      final c = container();
      await c.read(app07HomeControllerProvider.future);

      expect(await c.read(app07HomeControllerProvider.notifier).leaveDissolvedGroup(1), isNull);
      expect(repo.chosen, isEmpty);
    },
  );

  testWidgets('AT-08 (APP-46): mỗi lần mở bảng lấy lại danh sách từ máy chủ, không dùng bản lưu', (
    tester,
  ) async {
    when(() => api.getMyGroups()).thenAnswer((_) async {
      listCalls++;
      return _mine(listCalls == 1 ? [hanoi, hcm] : [hanoi]);
    });
    await open(tester);
    expect(find.text('Đi Là Chụp'), findsOneWidget);
    await tester.tap(find.text('Mây Lang Thang'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(listCalls, 2);
    expect(find.text('Đi Là Chụp'), findsNothing);
  });
}
