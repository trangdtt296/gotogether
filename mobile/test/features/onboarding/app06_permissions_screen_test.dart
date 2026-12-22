import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app06_permissions_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Prefs extends Mock implements LocalPrefsStorage;

/// Quyền giả theo từng loại; ghi lại những quyền đã xin.
class _Permissions extends AppPermissions {
  _Permissions(this.states, {Map<AppPermission, AppPermissionState>? onRequest})
    : onRequest = onRequest ?? {};

  Map<AppPermission, AppPermissionState> states;
  final Map<AppPermission, AppPermissionState> onRequest;
  final List<AppPermission> requested = [];
  int settingsOpened = 0;

  @override
  Future<AppPermissionState> read(AppPermission p, {bool deniedInSession = false}) async =>
      states[p] ?? AppPermissionState.notAsked;

  @override
  Future<AppPermissionState> request(AppPermission p) async {
    requested.add(p);
    final result = onRequest[p] ?? AppPermissionState.granted;
    states = {...states, p: result};
    return result;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

void main() {
  late _Prefs prefs;

  setUp(() {
    prefs = _Prefs();
    when(prefs.markOnboardingDone).thenAnswer((_) async {});
    when(prefs.consumePendingDeepLink).thenAnswer((_) async => null);
  });

  Future<ScreenTestApp> open(WidgetTester tester, _Permissions permissions) => openScreenApp(
    tester,
    location: '/permissions',
    screens: {'/permissions': const App06PermissionsScreen()},
    overrides: [
      appPermissionsProvider.overrideWithValue(permissions),
      localPrefsStorageProvider.overrideWithValue(prefs),
    ],
  );

  Finder allow(int index) => find.widgetWithText(GtButton, 'Cho phép').at(index);

  testWidgets('AT-01 (APP-06): chưa cấp quyền nào thì thấy 3 thẻ, mỗi thẻ có "Cho phép"', (
    tester,
  ) async {
    await open(tester, _Permissions({}));

    expect(find.text('Bước 2 trên 2'), findsOneWidget);
    expect(find.text('Sẵn sàng đi chơi'), findsOneWidget);
    expect(find.text('Vị trí'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Thông báo'), findsOneWidget);
    expect(find.text(msgBody(MsgCode.MSG_06_04)), findsOneWidget);
    expect(find.text(msgBody(MsgCode.MSG_06_05)), findsOneWidget);
    expect(find.text('Báo nhiệm vụ mới mỗi tuần và nhắc trước khi hết hạn.'), findsOneWidget);
    expect(find.text('Cho phép'), findsNWidgets(3));
    expect(find.text('Bắt đầu chơi'), findsOneWidget);
  });

  testWidgets('AT-02 (APP-06): "Cho phép" ở thẻ Vị trí chỉ xin đúng quyền vị trí', (tester) async {
    final permissions = _Permissions({});
    await open(tester, permissions);

    await tapAndAdvance(tester, allow(0));

    expect(permissions.requested, [AppPermission.location]);
  });

  testWidgets('AT-03 (APP-06): cho phép thì thẻ hiện "Đã cho phép"', (tester) async {
    await open(tester, _Permissions({}));

    await tapAndAdvance(tester, allow(0));

    expect(find.text('Đã cho phép'), findsOneWidget);
    expect(find.text('Cho phép'), findsNWidgets(2));
  });

  testWidgets('AT-04 (APP-06): từ chối thì thẻ hiện "Đã từ chối" kèm "Mở Cài đặt"', (tester) async {
    final permissions = _Permissions(
      {},
      onRequest: {AppPermission.camera: AppPermissionState.denied},
    );
    await open(tester, permissions);

    await tapAndAdvance(tester, allow(1));

    expect(find.text('Đã từ chối'), findsOneWidget);
    expect(find.text('Mở Cài đặt'), findsOneWidget);
  });

  testWidgets('AT-05 (APP-06): chỉ cho vị trí gần đúng thì hiện "Cần vị trí chính xác"', (
    tester,
  ) async {
    final permissions = _Permissions(
      {},
      onRequest: {AppPermission.location: AppPermissionState.approximate},
    );
    await open(tester, permissions);

    await tapAndAdvance(tester, allow(0));

    expect(find.text('Cần vị trí chính xác'), findsOneWidget);
    expect(find.text('Mở Cài đặt'), findsOneWidget);
  });

  testWidgets(
    'AT-06 (APP-06): quyền đã bị từ chối từ trước thì hiện "Đã từ chối", không gọi hộp thoại',
    (tester) async {
      final permissions = _Permissions({AppPermission.location: AppPermissionState.denied});
      await open(tester, permissions);

      expect(find.text('Đã từ chối'), findsOneWidget);
      expect(find.text('Mở Cài đặt'), findsOneWidget);
      expect(permissions.requested, isEmpty);
    },
  );

  testWidgets('AT-07 (APP-06): "Mở Cài đặt", bật quyền, quay lại app thì thẻ tự cập nhật', (
    tester,
  ) async {
    final permissions = _Permissions({AppPermission.location: AppPermissionState.denied});
    await open(tester, permissions);

    await tapAndAdvance(tester, find.text('Mở Cài đặt'));
    expect(permissions.settingsOpened, 1);
    permissions.states = {AppPermission.location: AppPermissionState.granted};
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await advance(tester);

    expect(find.text('Đã từ chối'), findsNothing);
    expect(find.text('Đã cho phép'), findsOneWidget);
  });

  testWidgets(
    'AT-08 (APP-06): Android 12 trở xuống, hệ điều hành báo đã cấp thì thẻ Thông báo ghi "Đã cho phép"',
    (tester) async {
      // Việc coi quyền thông báo là đã cấp trên Android 12 trở xuống do hệ điều hành báo
      // (permission_handler); màn hình chỉ hiện đúng trạng thái đọc được.
      await open(tester, _Permissions({AppPermission.notification: AppPermissionState.granted}));

      expect(find.text('Đã cho phép'), findsOneWidget);
      expect(find.text('Cho phép'), findsNWidgets(2));
    },
  );

  testWidgets('AT-09 (APP-06): chưa cấp đủ quyền vẫn bấm "Bắt đầu chơi" được, sang APP-07', (
    tester,
  ) async {
    final app = await open(tester, _Permissions({}));

    await tapAndAdvance(tester, find.text('Bắt đầu chơi'));

    verify(prefs.markOnboardingDone).called(1);
    expect(app.path, Routes.app07Home);
  });

  testWidgets('AT-10 (APP-06): có link đang chờ mở thì "Bắt đầu chơi" mở màn hình của link', (
    tester,
  ) async {
    when(prefs.consumePendingDeepLink).thenAnswer((_) async => '/missions/42');
    final app = await open(tester, _Permissions({}));

    await tapAndAdvance(tester, find.text('Bắt đầu chơi'));

    expect(app.path, '/missions/42');
  });

  testWidgets('AT-11 (APP-06): bấm Back (Android) giống "Bắt đầu chơi", không quay lại APP-05', (
    tester,
  ) async {
    final app = await open(tester, _Permissions({}));

    await tester.binding.handlePopRoute();
    await advance(tester);

    verify(prefs.markOnboardingDone).called(1);
    expect(app.path, Routes.app07Home);
  });

  test(
    'AT-14 (APP-06): quyền thông báo bị từ chối thì APP-07 hiện dải nhắc, đóng rồi 14 ngày sau mới hiện lại',
    () {},
    skip:
        'APP-07 BR-09 chưa làm: app chưa có dải nhắc "Bật thông báo" (docs/ba-notes.md 21/12/2026)',
  );
}
