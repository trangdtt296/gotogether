import 'package:camera/camera.dart' show CameraPreview;
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/data/dual_photo_service.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/screens/app18_capture_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Photos extends Mock implements DualPhotoService;

void main() {
  late FakeCamera camera;
  late FakePermissions permissions;
  late _Photos photos;
  Object? failed;

  setUp(() {
    failed = null;
    camera = FakeCamera();
    CameraPlatform.instance = camera;
    permissions = FakePermissions(AppPermissionState.granted);
    photos = _Photos();
  });

  void faces(int count) =>
      when(
        () => photos.process(
          backPath: any(named: 'backPath'),
          frontPath: any(named: 'frontPath'),
        ),
      ).thenAnswer(
        (_) async =>
            DualPhoto(path: '/khong-co/dual.jpg', faceCount: count, capturedAt: DateTime.now()),
      );

  Future<ScreenTestApp> open(
    WidgetTester tester, {
    Duration left = const Duration(minutes: 2),
    int minFaces = 2,
  }) => openScreenApp(
    tester,
    location: '/capture',
    screens: {
      '/capture': App18CaptureScreen(
        args: App18Args(
          missionId: 5,
          groupId: 3,
          attemptId: 9,
          minFaces: minFaces,
          deadline: DateTime.now().add(left),
        ),
      ),
    },
    overrides: [
      appPermissionsProvider.overrideWithValue(permissions),
      dualPhotoServiceProvider.overrideWithValue(photos),
    ],
    routes: [
      GoRoute(
        path: '/missions/:id/failed',
        builder: (_, state) {
          failed = state.extra;
          return const Text('APP-21');
        },
      ),
    ],
  );

  /// Bấm chụp rồi chờ hết 3 giây đếm ngược của camera trước.
  Future<void> shoot(WidgetTester tester) async {
    await tapAndAdvance(tester, find.bySemanticsLabel('Chụp ảnh'));
    for (var i = 0; i < 4; i++) {
      await advance(tester);
    }
  }

  testWidgets('AT-01 (APP-18): mở camera sau, có đồng hồ, không có lối chọn ảnh có sẵn', (
    tester,
  ) async {
    await open(tester);

    expect(camera.opened, [CameraLensDirection.back]);
    expect(find.textContaining(RegExp(r'^[12]:\d\d$')), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
    for (final label in ['Đóng', 'Bật đèn flash', 'Chụp ảnh']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(find.textContaining('Thư viện'), findsNothing);
  });

  testWidgets('AT-01 (APP-18): "×", đồng hồ, flash nằm trên cùng, không đè khung chụp', (
    tester,
  ) async {
    await open(tester);
    final previewTop = tester.getRect(find.byType(CameraPreview)).top;

    for (final f in [
      find.bySemanticsLabel('Đóng'),
      find.textContaining(RegExp(r'^[12]:\d\d$')),
      find.bySemanticsLabel('Bật đèn flash'),
    ]) {
      expect(tester.getRect(f).bottom, lessThan(100));
      expect(tester.getRect(f).bottom, lessThanOrEqualTo(previewTop));
    }
  });

  testWidgets('AT-01 (APP-18): thanh trạng thái chữ sáng trên nền đậm', (tester) async {
    await open(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('AT-02 (APP-18): đủ 2 khuôn mặt thì chụp sau rồi trước, mở APP-19', (tester) async {
    faces(2);
    final app = await open(tester);

    await shoot(tester);

    expect(camera.shots, [CameraLensDirection.back, CameraLensDirection.front]);
    expect(app.path, '/missions/5/review');
  });

  testWidgets('AT-03 (APP-18): chưa đủ 2 khuôn mặt thì MSG-18-04, "Chụp lại" về camera sau', (
    tester,
  ) async {
    faces(1);
    final app = await open(tester);

    await shoot(tester);
    expect(find.text(msgBody(MsgCode.MSG_18_04, {'số': 2})), findsOneWidget);
    expect(app.path, '/capture');
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_18_04).buttons));

    expect(camera.opened.last, CameraLensDirection.back);
    expect(find.textContaining(RegExp(r'^[12]:\d\d$')), findsOneWidget);
  });

  testWidgets('AT-09 (APP-18): tối thiểu 3 thì ảnh 2 khuôn mặt bị chặn, 3 thì qua', (tester) async {
    faces(2);
    final app = await open(tester, minFaces: 3);

    await shoot(tester);
    expect(find.textContaining('ít nhất 3 khuôn mặt'), findsOneWidget);
    expect(app.path, '/capture');
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_18_04).buttons));

    faces(3);
    await shoot(tester);
    expect(app.path, '/missions/5/review');
  });

  testWidgets('AT-04 (APP-18): từ chối quyền camera thì MSG-18-01, "Mở Cài đặt"', (tester) async {
    permissions.state = AppPermissionState.denied;
    await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_18_01)), findsOneWidget);
    expect(camera.opened, isEmpty);

    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_18_01).buttonLabels.last));

    expect(permissions.settingsOpened, 1);
  });

  testWidgets('AT-05 (APP-18): camera lỗi thì MSG-18-03, "Thử lại" mở lại camera', (tester) async {
    camera.broken = true;
    await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_18_03)), findsOneWidget);

    camera.broken = false;
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_18_03).buttons));

    expect(camera.opened, [CameraLensDirection.back]);
  });

  testWidgets('AT-06 (APP-18): "×" hỏi MSG-18-02, "Ở lại" tiếp tục, "Dừng" về APP-09', (
    tester,
  ) async {
    final app = await open(tester);
    final labels = msgInfo(MsgCode.MSG_18_02).buttonLabels;

    await tapAndAdvance(tester, find.bySemanticsLabel('Đóng'));
    await tapAndAdvance(tester, find.text(labels.first));
    expect(app.path, '/capture');

    await tester.binding.handlePopRoute();
    await advance(tester);
    await tapAndAdvance(tester, find.text(labels.last));
    expect(app.path, '/missions/5');
  });

  testWidgets('AT-07 (APP-18): còn dưới 30 giây đổi màu, hết giờ mở APP-21 (MSG-21-04)', (
    tester,
  ) async {
    await open(tester, left: const Duration(seconds: 2));
    final box = tester.widget<DecoratedBox>(
      find.ancestor(of: find.text('0:02'), matching: find.byType(DecoratedBox)).first,
    );
    final danger = tester.element(find.text('0:02')).gt.danger;
    expect((box.decoration as BoxDecoration).color, danger);

    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2100)));
    await advance(tester);

    expect((failed! as App21Args).code, MsgCode.MSG_21_04);
  });

  testWidgets('AT-08 (APP-18): app ở nền tới quá hạn, mở lại thì sang APP-21', (tester) async {
    await open(tester, left: const Duration(seconds: 1));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1100)));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await advance(tester);

    expect((failed! as App21Args).code, MsgCode.MSG_21_04);
  });
}
