// APP-08 AT-01 → AT-12 (phần ứng dụng): bảng chọn thành phố. Phần máy chủ (thứ tự, số nhiệm vụ,
// thành phố đang đứng) ở AppCityListAcceptanceIntegrationTest.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/location/current_location.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app07_home_controller.dart';
import 'package:gotogether/features/home/presentation/controllers/app08_city_picker_controller.dart';
import 'package:gotogether/features/home/presentation/widgets/city_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

class _Perms implements AppPermissions {
  _Perms(this.state);

  AppPermissionState state;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<AppPermissionState> read(AppPermission p, {bool deniedInSession = false}) async => state;

  @override
  Future<AppPermissionState> request(AppPermission p) async {
    requests++;
    return state;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Location implements CurrentLocation {
  _Location(this.result);

  /// `null` là không bao giờ trả về (chờ quá 5 giây).
  final Future<({double latitude, double longitude})?> Function() result;

  @override
  Future<({double latitude, double longitude})?> read() => result();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Analytics implements AnalyticsTracker {
  final events = <String>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) => events.add(event);
}

class _Repo implements HomeRepository {
  _Repo({List<HomeCityOption>? cities})
    : cities_ =
          cities ??
          const [
            HomeCityOption(id: 1, name: 'Hà Nội', missionCount: 3),
            HomeCityOption(id: 2, name: 'TP. Hồ Chí Minh', missionCount: 3),
            HomeCityOption(id: 3, name: 'Đà Nẵng'),
          ];

  final List<HomeCityOption> cities_;
  int? nearby;
  AppFailure? failure;
  final chosen = <int>[];
  int loads = 0;
  int cityCalls = 0;

  @override
  Future<HomeCityList> cities({double? latitude, double? longitude}) async {
    cityCalls++;
    if (failure != null) throw failure!;
    return HomeCityList(cities: cities_, nearbyCityId: latitude == null ? null : nearby);
  }

  @override
  Future<void> chooseCity(int cityId) async => chosen.add(cityId);

  @override
  Future<HomeData> load() async {
    loads++;
    final city = chosen.isEmpty ? 1 : chosen.last;
    return HomeData(
      displayName: 'Minh Anh',
      city: HomeCity(id: city, name: 'Thành phố $city'),
      groups: const [],
      maxMembers: 5,
      missions: const [],
      missionAreaStatus: MissionAreaStatus.noSeason,
      missionPoints: const HomeMissionPoints(easy: 1, medium: 2, hard: 3),
      weekPoints: 0,
      serverTime: DateTime.now(),
      unreadNotifications: 0,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repo repo;
  late _Perms perms;
  late _Analytics analytics;
  CityPickerLocation foundLocation = const LocationFound(10.77, 106.7);

  setUp(() {
    repo = _Repo();
    perms = _Perms(AppPermissionState.granted);
    analytics = _Analytics();
    foundLocation = const LocationFound(10.77, 106.7);
  });

  /// Mở bảng, trả về danh sách lựa chọn người dùng (null khi đóng bảng).
  Future<List<CityPick?>> open(WidgetTester tester, {int current = 1, HomeCity? known}) async {
    final picks = <CityPick?>[];
    await tester.pumpWidget(
      ProviderScope(
        retry: noProviderRetry,
        overrides: [
          homeRepositoryProvider.overrideWithValue(repo),
          appPermissionsProvider.overrideWithValue(perms),
          app08LocationProvider.overrideWith((ref) async => foundLocation),
          analyticsTrackerProvider.overrideWithValue(analytics),
        ],
        child: MaterialApp(
          theme: GtTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => picks.add(
                  await showCityPickerSheet(context, currentCityId: current, knownNearby: known),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return picks;
  }

  testWidgets(
    'AT-01 (APP-08): hiện danh sách, thành phố đang xem có dấu chọn, số nhiệm vụ, ghi chú',
    (tester) async {
      await open(tester);

      expect(find.text('Chọn thành phố'), findsOneWidget);
      expect(
        find.text('Xem nhiệm vụ tuần này của thành phố khác, ví dụ khi đi du lịch.'),
        findsOneWidget,
      );
      final names = ['Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng'];
      final tops = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
      expect(tops, [...tops]..sort(), reason: 'đúng thứ tự máy chủ trả (admin đặt)');
      expect(find.text('3 nhiệm vụ tuần này'), findsNWidgets(2));
      // Dấu chọn chỉ ở thành phố đang xem
      expect(
        find.byType(GtIcon).evaluate().where((e) => (e.widget as GtIcon).name == GtIconName.check),
        hasLength(1),
      );
      expect(
        find.text('Khi check-in, app kiểm tra bạn có đang ở đúng thành phố của nhiệm vụ không.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('AT-02 (APP-08): thành phố chưa mở mùa ghi "Chưa mở mùa"', (tester) async {
    await open(tester);

    expect(find.text('Chưa mở mùa'), findsOneWidget);
  });

  testWidgets('AT-03 (APP-08): bấm thành phố khác thì đóng bảng và trả về lựa chọn (AC-01)', (
    tester,
  ) async {
    final picks = await open(tester);

    await tester.tap(find.text('TP. Hồ Chí Minh'));
    await tester.pumpAndSettle();

    expect(find.text('Chọn thành phố'), findsNothing);
    expect(picks.single, (id: 2, fromLocation: false));
  });

  test(
    'AT-03 (APP-08): chọn thành phố chỉ lưu thành phố đang xem trên máy và tải lại Trang chủ',
    () async {
      final container = ProviderContainer.test(
        retry: noProviderRetry,
        overrides: [
          homeRepositoryProvider.overrideWithValue(repo),
          analyticsTrackerProvider.overrideWithValue(analytics),
        ],
      );
      await container.read(app07HomeControllerProvider.future);

      await container.read(app07HomeControllerProvider.notifier).selectCity(2, fromLocation: false);

      // BR-02: chỉ gọi lưu lựa chọn trên máy, không có lệnh đổi thành phố chính trong hồ sơ
      expect(repo.chosen, [2]);
      expect(container.read(app07HomeControllerProvider).value!.city.id, 2);
      expect(repo.loads, 2);
    },
  );

  test('AT-05 (APP-08): chọn lại đúng thành phố đang xem thì không lưu, không tải lại', () async {
    final container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [
        homeRepositoryProvider.overrideWithValue(repo),
        analyticsTrackerProvider.overrideWithValue(analytics),
      ],
    );
    await container.read(app07HomeControllerProvider.future);

    await container.read(app07HomeControllerProvider.notifier).selectCity(1, fromLocation: false);

    expect(repo.chosen, isEmpty);
    expect(repo.loads, 1);
  });

  testWidgets('AT-05 (APP-08): bấm lại thành phố đang xem thì bảng đóng', (tester) async {
    final picks = await open(tester);

    await tester.tap(find.text('Hà Nội'));
    await tester.pumpAndSettle();

    expect(find.text('Chọn thành phố'), findsNothing);
    expect(picks.single!.id, 1);
  });

  testWidgets(
    'AT-06 (APP-08): có vị trí trong thành phố thì hiện ô "Bạn đang ở", bấm để chọn (A1, AC-02)',
    (tester) async {
      repo.nearby = 2;
      final picks = await open(tester);

      expect(find.textContaining('Bạn đang ở', findRichText: true), findsOneWidget);
      await tester.tap(find.textContaining('Bạn đang ở', findRichText: true));
      await tester.pumpAndSettle();

      expect(picks.single, (id: 2, fromLocation: true));
    },
  );

  testWidgets(
    'AT-07 (APP-08): chưa cấp quyền vị trí thì hiện MSG-08-01, bấm "Bật" xin quyền (A2, AC-03)',
    (tester) async {
      perms.state = AppPermissionState.notAsked;
      foundLocation = const LocationNotAllowed(blocked: false);
      await open(tester);

      expect(find.text('Bật vị trí để gợi ý thành phố bạn đang ở.'), findsOneWidget);
      await tester.tap(find.text('Bật'));
      await tester.pumpAndSettle();

      expect(perms.requests, 1);
      expect(perms.settingsOpened, 0);
    },
  );

  testWidgets('AT-07 (APP-08): đã từ chối quyền thì "Bật" mở Cài đặt', (tester) async {
    perms.state = AppPermissionState.denied;
    foundLocation = const LocationNotAllowed(blocked: true);
    await open(tester);

    await tester.tap(find.text('Bật'));
    await tester.pumpAndSettle();

    expect(perms.settingsOpened, 1);
    expect(perms.requests, 0);
  });

  testWidgets(
    'AT-08 (APP-08): vị trí ngoài các thành phố thì hiện MSG-08-02, vẫn chọn được trong danh sách',
    (tester) async {
      repo.nearby = null;
      final picks = await open(tester);

      expect(find.text('Bạn đang ở ngoài các thành phố GoTogether đang hỗ trợ.'), findsOneWidget);
      await tester.tap(find.text('Đà Nẵng'));
      await tester.pumpAndSettle();
      expect(picks.single!.id, 3);
    },
  );

  testWidgets('AT-09 (APP-08): quá 5 giây không có vị trí thì coi như không có vị trí (E1)', (
    tester,
  ) async {
    final never = Completer<({double latitude, double longitude})?>();
    final container = ProviderContainer.test(
      overrides: [
        appPermissionsProvider.overrideWithValue(perms),
        currentLocationProvider.overrideWithValue(_Location(() => never.future)),
      ],
    );
    CityPickerLocation? result;
    unawaited(container.read(app08LocationProvider.future).then((v) => result = v));

    await tester.pump(const Duration(seconds: 4));
    expect(result, isNull, reason: 'chưa hết 5 giây thì còn chờ');
    await tester.pump(const Duration(seconds: 2));
    expect(result, isA<LocationUnavailable>());
  });

  testWidgets('AT-09 (APP-08): không lấy được vị trí thì ẩn ô vị trí, danh sách vẫn dùng', (
    tester,
  ) async {
    foundLocation = const LocationUnavailable();
    final picks = await open(tester);

    expect(find.textContaining('Bạn đang ở', findRichText: true), findsNothing);
    expect(find.text('Bật vị trí để gợi ý thành phố bạn đang ở.'), findsNothing);
    await tester.tap(find.text('Hà Nội'));
    await tester.pumpAndSettle();
    expect(picks.single!.id, 1);
  });

  testWidgets(
    'AT-10 (APP-08): mất mạng thì hiện banner MSG-47-01, danh sách rỗng, "Thử lại" tải lại, ô vị trí dùng thành phố đã biết',
    (tester) async {
      repo.failure = const AppFailure(kind: FailureKind.network);
      await open(tester, known: const HomeCity(id: 2, name: 'TP. Hồ Chí Minh'));

      expect(find.text('Mất kết nối mạng'), findsOneWidget);
      expect(find.text('Hà Nội'), findsNothing);
      expect(find.textContaining('Bạn đang ở', findRichText: true), findsOneWidget);

      repo.failure = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Hà Nội'), findsOneWidget);
      expect(find.text('Mất kết nối mạng'), findsNothing);
    },
  );

  testWidgets('AT-11 (APP-08): vuốt bảng xuống thì đóng và giữ thành phố cũ (A4, AC-04)', (
    tester,
  ) async {
    final picks = await open(tester);

    await tester.drag(find.text('Chọn thành phố'), const Offset(0, 800));
    await tester.pumpAndSettle();

    expect(find.text('Chọn thành phố'), findsNothing);
    expect(picks.single, isNull);
    expect(repo.chosen, isEmpty);
  });

  testWidgets(
    'AT-12 (APP-08): thành phố thêm mới ở máy chủ có trong danh sách, không cần cập nhật app',
    (tester) async {
      repo = _Repo(
        cities: const [
          HomeCityOption(id: 1, name: 'Hà Nội', missionCount: 3),
          HomeCityOption(id: 9, name: 'Hải Phòng'),
        ],
      );
      await open(tester);

      expect(find.text('Hải Phòng'), findsOneWidget);
    },
  );
}
