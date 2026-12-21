import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/location/current_location.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/data/places_api.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:gotogether/features/proposals/presentation/screens/app30_place_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Api extends Mock implements PlacesApi;

class _NoLocation extends CurrentLocation {
  const _NoLocation();

  @override
  Future<({double latitude, double longitude})?> readPrecise() async => null;
}

const _env = AppEnv(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
);

const _area = PlaceArea(cityId: 1, cityName: 'Hà Nội', centerLat: 21.03, centerLng: 105.85);

void main() {
  late _Api api;
  late FakePermissions permissions;
  PlaceChoice? chosen;

  setUp(() {
    chosen = null;
    permissions = FakePermissions(AppPermissionState.granted);
    api = _Api();
    when(() => api.getArea(1)).thenAnswer((_) async => _area);
    when(() => api.getPin(1, any(), any())).thenAnswer(
      (_) async => const PlacePin(insideCity: true, name: 'Phở Thìn', address: '13 Lò Đúc'),
    );
  });

  Future<ScreenTestApp> open(WidgetTester tester) async {
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {'/start': const Scaffold()},
      overrides: [
        placesApiProvider.overrideWithValue(api),
        appEnvProvider.overrideWithValue(_env),
        currentLocationProvider.overrideWithValue(const _NoLocation()),
        appPermissionsProvider.overrideWithValue(permissions),
      ],
      routes: [GoRoute(path: '/place', builder: (_, _) => const App30PlaceScreen(cityId: 1))],
    );
    app.router.push<PlaceChoice>('/place').then((value) => chosen = value).ignore();
    await advance(tester);
    return app;
  }

  Future<void> drag(WidgetTester tester) async {
    await tester.drag(find.byType(FlutterMap), const Offset(120, 80));
    await advance(tester);
  }

  Finder confirm([String label = 'Chọn địa điểm này']) => find.widgetWithText(GtButton, label);

  testWidgets('AT-01 (APP-30): bản đồ mở ở thành phố đã chọn, ghim giữa màn hình', (tester) async {
    await open(tester);

    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCenter.latitude, 21.03);
    expect(map.options.initialCenter.longitude, 105.85);
    verify(() => api.getPin(1, 21.03, 105.85)).called(1);
  });

  testWidgets('AT-02 (APP-30): kéo bản đồ cập nhật địa chỉ, chọn thì trả điểm về', (tester) async {
    await open(tester);
    await drag(tester);
    expect(find.text('Phở Thìn, 13 Lò Đúc'), findsOneWidget);

    await tapAndAdvance(tester, confirm());

    expect((chosen! as PinnedPlaceChoice).name, 'Phở Thìn');
    expect((chosen! as PinnedPlaceChoice).address, '13 Lò Đúc');
  });

  testWidgets('AT-03 (APP-30): ghim ngoài thành phố thì MSG-30-01, nút chọn khóa', (tester) async {
    when(() => api.getPin(1, any(), any()))
        .thenAnswer((_) async => const PlacePin(insideCity: false));
    await open(tester);

    await drag(tester);

    expect(
      find.text(fillMsgParams(msgBody(MsgCode.MSG_30_01), {'thành phố': 'Hà Nội'})),
      findsOneWidget,
    );
    expect(tester.widget<GtButton>(confirm()).onPressed, isNull);
  });

  testWidgets('AT-04 (APP-30): gõ từ 3 ký tự mới tìm, chọn kết quả thì bản đồ tới đó', (
    tester,
  ) async {
    when(() => api.search(1, 'phở')).thenAnswer(
      (_) async => const PlaceList(
        places: [
          Place(id: 'a', name: 'Phở Bát Đàn', address: '49 Bát Đàn', latitude: 21, longitude: 105),
        ],
      ),
    );
    await open(tester);

    await tester.enterText(find.byType(EditableText), 'ph');
    await advance(tester);
    verifyNever(() => api.search(any(), any()));
    await tester.enterText(find.byType(EditableText), 'phở');
    await advance(tester);
    await tapAndAdvance(tester, find.text('Phở Bát Đàn'));

    verify(() => api.getPin(1, 21, 105)).called(1);
    await tapAndAdvance(tester, confirm());
    expect((chosen! as PinnedPlaceChoice).latitude, 21);
  });

  testWidgets('AT-05 (APP-30): tìm không thấy thì ghi "Không tìm thấy địa điểm"', (tester) async {
    when(() => api.search(1, 'zzz')).thenAnswer((_) async => const PlaceList(places: []));
    await open(tester);

    await tester.enterText(find.byType(EditableText), 'zzz');
    await advance(tester);

    expect(find.textContaining('Không tìm thấy địa điểm phù hợp ở Hà Nội'), findsOneWidget);
  });

  testWidgets('AT-06 (APP-30): điểm không có địa chỉ thì ghi "Điểm đã ghim" kèm tọa độ', (
    tester,
  ) async {
    when(() => api.getPin(1, any(), any()))
        .thenAnswer((_) async => const PlacePin(insideCity: true));
    await open(tester);
    await drag(tester);
    expect(find.text('Điểm đã ghim'), findsOneWidget);

    await tapAndAdvance(tester, confirm());

    final pinned = chosen! as PinnedPlaceChoice;
    expect(pinned.name, 'Điểm đã ghim');
    expect(pinned.address, matches(RegExp(r'^-?\d+\.\d{5}, -?\d+\.\d{5}$')));
  });

  testWidgets('AT-07 (APP-30): đã từ chối vị trí thì MSG-30-02, "Mở Cài đặt" mở cài đặt', (
    tester,
  ) async {
    permissions.state = AppPermissionState.denied;
    await open(tester);

    await tapAndAdvance(tester, find.byTooltip('Vị trí hiện tại'));
    expect(find.text(msgBody(MsgCode.MSG_30_02)), findsOneWidget);
    await tapAndAdvance(tester, find.text('Mở Cài đặt'));

    expect(permissions.settingsOpened, 1);
  });

  testWidgets('AT-08 (APP-30): bật "Tự do trong thành phố" thì ẩn ghim, trả lựa chọn tự do', (
    tester,
  ) async {
    await open(tester);

    await tapAndAdvance(tester, find.byType(Switch));
    await tapAndAdvance(tester, confirm('Dùng tự do trong thành phố'));

    expect(chosen, const PlaceChoice.free());
  });
}
