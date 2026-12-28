import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/passport_api.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/screens/app23_stamp_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Api extends Mock implements PassportApi;

class _Saver extends Mock implements PhotoSaver;

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

StampDetail _stamp(int id, {bool leftGroup = false, bool hidden = false, int? prev, int? next}) =>
    StampDetail(
      missionId: id,
      difficulty: PassportDifficulty.medium,
      points: 2,
      weekNo: 3,
      missionTitle: 'Nhiệm vụ $id',
      cityName: 'Hà Nội',
      completedAt: DateTime(2026, 11, 21, 19, 5),
      groupName: 'Team Bánh Mì',
      leftGroup: leftGroup,
      photoHidden: hidden,
      place: 'Lò Đúc',
      prevMissionId: prev,
      nextMissionId: next,
    );

void main() {
  late _Api api;
  late _Saver saver;
  late FakePermissions permissions;

  setUpAll(() async {
    // AT-09 đo bằng font thật: font mặc định của test rộng hơn nhiều
    for (final (family, file) in [
      (GtFonts.display, 'Nunito-Black.ttf'),
      (GtFonts.body, 'BeVietnamPro-Bold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file'))).load();
    }
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(Colors.white);
  });

  setUp(() {
    api = _Api();
    saver = _Saver();
    permissions = FakePermissions(AppPermissionState.granted);
    when(() => api.getStamp(5)).thenAnswer((_) async => _stamp(5));
    when(() => api.getStampPhoto(any())).thenAnswer((_) async => _png);
  });

  void save(SaveResult result) =>
      when(() => saver.save(any(), logoColor: any(named: 'logoColor')))
          .thenAnswer((_) async => result);

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/stamp',
    screens: {'/stamp': const App23StampScreen(missionId: 5)},
    overrides: [
      passportApiProvider.overrideWithValue(api),
      photoSaverProvider.overrideWithValue(saver),
      appPermissionsProvider.overrideWithValue(permissions),
    ],
  );

  testWidgets('AT-01 (APP-23): đủ ảnh, tem, thông tin và dòng nhóm; không có tên thành viên', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(Image), findsWidgets);
    expect(find.text('Tuần 3'), findsOneWidget);
    expect(find.text('Nhiệm vụ 5'), findsWidgets);
    expect(find.text('19:05, Thứ Bảy 21.11.2026, Lò Đúc'), findsOneWidget);
    expect(find.text('Nhóm “Team Bánh Mì” đã hoàn thành nhiệm vụ'), findsWidgets);
    expect(find.byType(GtAvatar), findsNothing);
  });

  testWidgets('AT-02 (APP-23): vuốt ảnh chuyển sang tem sau và tem trước', (tester) async {
    when(() => api.getStamp(5)).thenAnswer((_) async => _stamp(5, next: 6));
    when(() => api.getStamp(6)).thenAnswer((_) async => _stamp(6, prev: 5));
    await open(tester);
    Future<void> swipe(double dx) async {
      await tester.fling(find.byType(AspectRatio).first, Offset(dx, 0), 800);
      await advance(tester);
    }

    await swipe(-200);
    expect(find.text('Nhiệm vụ 6'), findsWidgets);
    await swipe(200);
    expect(find.text('Nhiệm vụ 5'), findsWidgets);
  });

  testWidgets('AT-03 (APP-23): "Tải ảnh" lưu vào thư viện, hiện MSG-23-01', (tester) async {
    save(SaveResult.saved);
    await open(tester);

    await tapAndAdvance(tester, find.text('Tải ảnh'));

    verify(() => saver.save(any(), logoColor: any(named: 'logoColor'))).called(1);
    expect(toasts(), [msgBody(MsgCode.MSG_23_01)]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-04 (APP-23): chưa cho phép lưu thì MSG-23-03, "Mở Cài đặt"', (tester) async {
    save(SaveResult.denied);
    await open(tester);

    await tapAndAdvance(tester, find.text('Tải ảnh'));
    expect(find.text(msgBody(MsgCode.MSG_23_03)), findsOneWidget);
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_23_03).buttonLabels.last));

    expect(permissions.settingsOpened, 1);
  });

  testWidgets('AT-05 (APP-23): "Xem nhiệm vụ" mở APP-09', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Xem nhiệm vụ'));

    expect(app.path, '/missions/5');
  });

  testWidgets('AT-06 (APP-23): đã rời nhóm vẫn xem, tải được, có chú thích, không có album', (
    tester,
  ) async {
    when(() => api.getStamp(5)).thenAnswer((_) async => _stamp(5, leftGroup: true));

    await open(tester);

    expect(
      find.text(fillMsgParams(msgBody(MsgCode.MSG_23_04), {'tên nhóm': 'Team Bánh Mì'})),
      findsOneWidget,
    );
    final download = tester.widget<GtButton>(find.widgetWithText(GtButton, 'Tải ảnh'));
    expect(download.onPressed, isNotNull);
    expect(find.textContaining('Album'), findsNothing);
  });

  testWidgets('AT-07 (APP-23): tem không thuộc hộ chiếu thì MSG-23-02 rồi quay lại', (
    tester,
  ) async {
    when(() => api.getStamp(5)).thenThrow(problem(403, MsgCode.MSG_23_02));
    final app = await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_23_02)), findsOneWidget);
    verifyNever(() => api.getStampPhoto(any()));

    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_23_02).buttons));

    expect(app.path, '/passport');
  });

  testWidgets('AT-08 (APP-23): ảnh bị ẩn thì hiện khung "Ảnh đã bị ẩn", không tải ảnh', (
    tester,
  ) async {
    when(() => api.getStamp(5)).thenAnswer((_) async => _stamp(5, hidden: true));

    await open(tester);

    expect(find.text('Ảnh đã bị ẩn'), findsOneWidget);
    verifyNever(() => api.getStampPhoto(any()));
  });

  for (final (width, scale) in [(360.0, 1.0), (390.0, 1.0), (390.0, 1.3), (360.0, 2.0)]) {
    testWidgets('AT-09 (APP-23): máy rộng $width, cỡ chữ x$scale thì hai nút hiện đủ chữ', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      tester.view.physicalSize = Size(width, 844);
      await advance(tester);

      expect(tester.takeException(), isNull);
      for (final label in ['Tải ảnh', 'Xem nhiệm vụ']) {
        final text = tester.renderObject<RenderParagraph>(find.text(label));
        expect(text.didExceedMaxLines, isFalse, reason: label);
      }
    });
  }
}
