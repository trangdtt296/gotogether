// Tiêu chí nghiệm thu APP-17 (docs/srs/APP-17.md mục 10) trên màn hình thật, API và GPS giả.
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/data/checkins_api.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/controllers/app17_checkin_controller.dart';
import 'package:gotogether/features/checkins/presentation/screens/app17_checkin_screen.dart';
import 'package:gotogether/features/missions/data/missions_api.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _MissionsApi extends Mock implements MissionsApi;

class _CheckinsApi extends Mock implements CheckinsApi;

class _Permissions extends Mock implements AppPermissions;

const _env = AppEnv(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
);

const _lat = 21.03;
const _lng = 105.85;

/// 0,001 độ vĩ khoảng 111 m.
Position _at(double lat, {double accuracy = 10}) => Position(
  latitude: lat,
  longitude: _lng,
  timestamp: DateTime.utc(2026, 12, 25),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

final _onePoint = MissionDetail(
  id: 5,
  cityId: 1,
  cityName: 'Hà Nội',
  title: 'Ăn phở sáng',
  description: 'x',
  difficulty: GtDifficulty.medium,
  points: 2,
  singlePoint: true,
  deadline: DateTime.utc(2026, 12, 27, 16, 59),
  groupStatus: MissionGroupStatus.ready,
  latitude: _lat,
  longitude: _lng,
  radiusM: 100,
  address: 'Phở Thìn, Lò Đúc',
  group: const MissionGroup(id: 3, name: 'Team Bánh Mì'),
);

final MissionDetail _free = _onePoint.copyWith(
  singlePoint: false,
  latitude: null,
  longitude: null,
  radiusM: null,
  address: null,
  area: const MissionArea(minLat: 20.5, minLng: 105.2, maxLat: 21.4, maxLng: 106.1),
);

final _accepted = CheckinResult(
  attemptId: 9,
  checkinAt: DateTime.utc(2026, 12, 25, 3),
  submitDeadlineAt: DateTime.utc(2026, 12, 25, 3, 2),
  distanceM: 0,
  minFaces: 3,
);

void main() {
  late _MissionsApi missions;
  late _CheckinsApi checkins;
  late _Permissions permissions;
  late StreamController<Position> gps;
  late AppPermissionState permission;
  Object? opened;

  setUp(() {
    missions = _MissionsApi();
    checkins = _CheckinsApi();
    permissions = _Permissions();
    gps = StreamController<Position>.broadcast();
    permission = AppPermissionState.granted;
    opened = null;
    when(() => permissions.read(AppPermission.location)).thenAnswer((_) async => permission);
    when(() => permissions.openSettings()).thenAnswer((_) async => true);
    when(() => checkins.checkin(5, any())).thenAnswer((_) async => _accepted);
  });
  tearDown(() => gps.close());

  /// Mở APP-17 từ APP-09.
  Future<ScreenTestApp> open(WidgetTester tester, [MissionDetail? mission]) async {
    when(() => missions.getMission(5)).thenAnswer((_) async => mission ?? _onePoint);
    GoRoute target(String path) => GoRoute(
      path: path,
      builder: (_, state) {
        opened = state.extra;
        return const SizedBox();
      },
    );
    final app = await openScreenApp(
      tester,
      location: '/missions/5',
      screens: {'/missions/5/checkin': const App17CheckinScreen(missionId: 5, groupId: 3)},
      routes: [target('/missions/5/capture'), target('/missions/5/failed')],
      overrides: [
        missionsApiProvider.overrideWithValue(missions),
        checkinsApiProvider.overrideWithValue(checkins),
        appPermissionsProvider.overrideWithValue(permissions),
        checkinPositionSourceProvider.overrideWithValue(() => gps.stream),
        appEnvProvider.overrideWithValue(_env),
      ],
    );
    unawaited(app.router.push('/missions/5/checkin'));
    await advance(tester);
    return app;
  }

  Future<void> move(WidgetTester tester, Position position) async {
    gps.add(position);
    await advance(tester);
  }

  final checkinButton = find.widgetWithText(GtButton, 'Check-in');
  bool enabled(WidgetTester tester) => tester.widget<GtButton>(checkinButton).onPressed != null;
  String body(String code) => msgInfo(code).body;

  testWidgets('AT-03 (APP-17): check-in hợp lệ thì sang thẳng APP-18 với đồng hồ 2 phút', (
    tester,
  ) async {
    final app = await open(tester);
    await move(tester, _at(_lat));

    final before = DateTime.now();
    await tapAndAdvance(tester, checkinButton);

    expect(app.path, '/missions/5/capture');
    final args = opened! as App18Args;
    expect(args.minFaces, 3); // APP-18 BR-07
    expect((args.attemptId, args.groupId), (9, 3));
    final left = args.deadline.difference(before);
    expect(left.inSeconds, inInclusiveRange(120, 125));
    final sent = verify(() => checkins.checkin(5, captureAny())).captured.single as Map;
    expect(sent, {
      'groupId': 3,
      'latitude': _lat,
      'longitude': _lng,
      'accuracyM': 10.0,
      'mocked': false,
    });
  });

  testWidgets('AT-04 (APP-17): ngoài vùng thì khóa nút và chỉ đường, vào vùng thì bấm được', (
    tester,
  ) async {
    final links = FakeUrlLauncher();
    UrlLauncherPlatform.instance = links;
    await open(tester);
    await move(tester, _at(_lat + 0.00207));

    expect(find.textContaining(RegExp(r'Còn cách khoảng 23\d m')), findsOneWidget);
    expect(find.text('Lại gần trong 100 m để check-in.'), findsOneWidget);
    expect(enabled(tester), isFalse);
    await tapAndAdvance(tester, find.text('Chỉ đường'));
    expect(Uri.decodeFull(links.opened.single), contains('$_lat,$_lng'));

    await move(tester, _at(_lat + 0.0004));
    expect(find.textContaining('Đã tới nơi (cách 4'), findsOneWidget);
    expect(find.textContaining('Lại gần trong'), findsNothing);
    expect(enabled(tester), isTrue);
    expect(find.text('Chỉ đường'), findsNothing);
  });

  testWidgets('AT-06 (APP-17): nhiệm vụ tự do check-in ở đâu trong thành phố cũng được', (
    tester,
  ) async {
    await open(tester, _free);
    await move(tester, _at(20.6));
    expect(find.text('Bạn đang ở Hà Nội'), findsOneWidget);
    expect(enabled(tester), isTrue);

    await move(tester, _at(16));
    expect(find.text('Bạn đang ở ngoài Hà Nội'), findsOneWidget);
    expect(find.textContaining('Lại gần trong'), findsNothing);
    expect(enabled(tester), isFalse);
    expect(find.text('Chỉ đường'), findsNothing);
  });

  for (final missing in [AppPermissionState.denied, AppPermissionState.approximate]) {
    testWidgets('AT-07 (APP-17): quyền ${missing.name} thì MSG-17-01, bật xong quay lại là chạy', (
      tester,
    ) async {
      permission = missing;
      await open(tester);
      expect(find.text(body(MsgCode.MSG_17_01)), findsOneWidget);
      expect(checkinButton, findsNothing);
      expect(gps.hasListener, isFalse);

      await tapAndAdvance(tester, find.text('Mở Cài đặt'));
      verify(() => permissions.openSettings()).called(1);
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      permission = AppPermissionState.granted;
      [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await advance(tester);

      expect(gps.hasListener, isTrue);
      await move(tester, _at(_lat));
      expect(enabled(tester), isTrue);
    });
  }

  testWidgets('AT-08 (APP-17): sai số lớn quá 20 giây thì MSG-17-02, đủ chính xác thì mở nút', (
    tester,
  ) async {
    await open(tester);
    await move(tester, _at(_lat, accuracy: 80));
    expect(find.text('Đang xác định vị trí…'), findsOneWidget);
    expect(enabled(tester), isFalse);

    await tester.pump(const Duration(seconds: 20));
    expect(find.text(body(MsgCode.MSG_17_02)), findsOneWidget);
    expect(enabled(tester), isFalse);

    await move(tester, _at(_lat, accuracy: 12));
    expect(find.text(body(MsgCode.MSG_17_02)), findsNothing);
    expect(enabled(tester), isTrue);
  });

  /// Lần gửi đầu gặp [error], lần sau hợp lệ.
  void failOnce(DioException error) {
    var calls = 0;
    when(() => checkins.checkin(5, any())).thenAnswer((_) async {
      if (calls++ == 0) throw error;
      return _accepted;
    });
  }

  for (final (name, error, code, banner) in [
    (
      'AT-09 (APP-17): máy chủ báo sai số vượt mức ADM-22 thì MSG-17-02',
      problem(422, MsgCode.MSG_17_02),
      MsgCode.MSG_17_02,
      false,
    ),
    (
      'AT-11 (APP-17): mất mạng thì MSG-17-04 kèm banner MSG-47-01',
      offline(),
      MsgCode.MSG_17_04,
      true,
    ),
    (
      'AT-12 (APP-17): máy chủ lỗi thì MSG-17-03, không có banner',
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: RequestOptions(), statusCode: 500),
      ),
      MsgCode.MSG_17_03,
      false,
    ),
  ]) {
    testWidgets('$name, "Thử lại" gửi check-in mới', (tester) async {
      failOnce(error);
      final app = await open(tester);
      await move(tester, _at(_lat));
      await tapAndAdvance(tester, checkinButton);

      expect(app.path, '/missions/5/checkin');
      expect(find.text(body(code)), findsOneWidget);
      expect(find.byType(GtNetworkBanner), banner ? findsOneWidget : findsNothing);

      await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Thử lại'));
      expect(app.path, '/missions/5/capture');
      verify(() => checkins.checkin(5, any())).called(2);
    });
  }

  for (final (at, code) in [
    ('AT-01', MsgCode.MSG_21_12),
    ('AT-05', MsgCode.MSG_21_01),
    ('AT-10', MsgCode.MSG_21_03),
    ('AT-13', MsgCode.MSG_21_06),
    ('AT-14', MsgCode.MSG_21_07),
    ('AT-14', MsgCode.MSG_21_10),
    ('AT-15', MsgCode.MSG_21_05),
  ]) {
    testWidgets('$at (APP-17): máy chủ từ chối $code thì mở APP-21 đúng lý do', (tester) async {
      failOnce(problem(409, code, {'x': 222}));
      final app = await open(tester);
      await move(tester, _at(_lat));
      await tapAndAdvance(tester, checkinButton);

      expect(app.path, '/missions/5/failed');
      final args = opened! as App21Args;
      expect((args.code, args.groupId, args.params['x']), (code, 3, 222));
      expect(gps.hasListener, isFalse);
    });
  }

  testWidgets('AT-19 (APP-17): luôn hiện nhóm được tính, kể cả khi thiếu quyền hoặc có lỗi', (
    tester,
  ) async {
    final group = find.textContaining('Làm cho nhóm Team Bánh Mì', findRichText: true);
    permission = AppPermissionState.denied;
    await open(tester);
    expect(find.text(body(MsgCode.MSG_17_01)), findsOneWidget);
    expect(group, findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    permission = AppPermissionState.granted;
    failOnce(offline());
    await open(tester);
    expect(find.text('Đang xác định vị trí…'), findsOneWidget);
    expect(group, findsOneWidget);
    await move(tester, _at(_lat));
    expect(group, findsOneWidget);
    await tapAndAdvance(tester, checkinButton);
    expect(find.text(body(MsgCode.MSG_17_04)), findsOneWidget);
    expect(group, findsOneWidget);
  });

  testWidgets('AT-20 (APP-17): luôn hiện độ khó, tên nhiệm vụ, địa điểm hoặc khu vực', (
    tester,
  ) async {
    await open(tester);
    await move(tester, _at(_lat));
    expect(find.byType(GtDifficultyBadge), findsOneWidget);
    expect(find.text('Vừa'), findsOneWidget);
    expect(find.text('Ăn phở sáng'), findsOneWidget);
    expect(find.text('Phở Thìn, Lò Đúc'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open(tester, _free);
    expect(find.text('Ăn phở sáng'), findsOneWidget);
    expect(find.text('Bất kỳ đâu ở Hà Nội'), findsOneWidget);
  });

  testWidgets('AT-21 (APP-17): bản đồ thấy cả vùng check-in và người chơi, có vòng sai số', (
    tester,
  ) async {
    MapCamera camera() => MapCamera.of(tester.element(find.byType(MarkerLayer)));
    await open(tester);
    // Cách khoảng 5 km
    await move(tester, _at(_lat + 0.045, accuracy: 30));

    var bounds = camera().visibleBounds;
    expect(bounds.contains(const LatLng(_lat, _lng)), isTrue);
    expect(bounds.contains(const LatLng(_lat + 0.045, _lng)), isTrue);
    final far = camera().zoom;
    final circles = tester.widget<CircleLayer>(find.byType(CircleLayer)).circles;
    expect(circles.map((c) => c.radius), [100, 30]);
    expect(find.text('© OpenStreetMap'), findsOneWidget);

    // Lại gần thì phóng to theo
    await move(tester, _at(_lat + 0.0004));
    bounds = camera().visibleBounds;
    expect(camera().zoom, greaterThan(far));
    expect(bounds.contains(const LatLng(_lat + 0.0004, _lng)), isTrue);

    // Nhích vài mét thì khung nhìn đứng yên
    final still = camera().center;
    await move(tester, _at(_lat + 0.00042));
    expect(camera().center, still);
  });

  testWidgets('AT-22 (APP-17): chữ hệ thống lớn thì không tràn khung, vẫn bấm được nút', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await open(tester);
    tester.view.physicalSize = const Size(360, 640);
    await move(tester, _at(_lat + 0.00207));
    expect(tester.takeException(), isNull);
    expect(find.text('Chỉ đường').hitTestable(), findsOneWidget);

    await move(tester, _at(_lat));
    await tapAndAdvance(tester, checkinButton);
    expect(app.path, '/missions/5/capture');
  });

  testWidgets('AT-17 (APP-17): bấm Back thì về APP-09 và dừng lấy vị trí', (tester) async {
    final app = await open(tester);
    await move(tester, _at(_lat));
    expect(gps.hasListener, isTrue);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(app.path, '/missions/5');
    expect(gps.hasListener, isFalse);
  });
}
