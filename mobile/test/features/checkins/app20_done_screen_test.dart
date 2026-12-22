import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:gotogether/features/checkins/presentation/screens/app20_done_screen.dart';
import 'package:gotogether/features/checkins/presentation/widgets/stamp_badge.dart';
import 'package:gotogether/features/missions/data/missions_api.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Api extends Mock implements MissionsApi;

/// PNG 1×1 làm ảnh kép.
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

void main() {
  final share = FakeShare();
  late _Api api;
  late File photo;

  setUpAll(() => SharePlatform.instance = share);

  setUp(() {
    share.shared.clear();
    photo = File('${Directory.systemTemp.createTempSync('app20').path}/dual.png')
      ..writeAsBytesSync(base64Decode(_png));
    api = _Api();
    when(() => api.getMission(5)).thenAnswer(
      (_) async => MissionDetail(
        id: 5,
        cityId: 1,
        cityName: 'Hà Nội',
        title: 'Ăn phở sáng',
        description: 'Mô tả',
        difficulty: GtDifficulty.medium,
        points: 2,
        singlePoint: false,
        deadline: DateTime.utc(2026, 12, 27, 16, 59),
        groupStatus: MissionGroupStatus.completed,
        group: const MissionGroup(id: 3, name: 'Nhóm Đi Đâu Đó'),
      ),
    );
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/done',
    screens: {
      '/done': App20DoneScreen(
        missionId: 5,
        args: App20Args(
          result: SubmitResult(
            completionId: 11,
            completedAt: DateTime(2026, 12, 20, 9),
            points: 2,
            memberCount: 3,
          ),
          photo: DualPhoto(path: photo.path, faceCount: 2, capturedAt: DateTime(2026, 12, 20, 9)),
          groupId: 3,
        ),
      ),
    },
    overrides: [missionsApiProvider.overrideWithValue(api)],
  );

  testWidgets('AT-01 (APP-20): có con tem, điểm, tên nhóm, ảnh kép; không có voucher, tem hiếm', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Hoàn thành!'), findsOneWidget);
    expect(find.byType(StampBadge), findsWidgets);
    expect(find.textContaining('+2 điểm cho Nhóm Đi Đâu Đó'), findsOneWidget);
    expect(find.text('Ăn phở sáng'), findsWidgets);
    expect(find.textContaining('voucher'), findsNothing);
    expect(find.textContaining('hiếm'), findsNothing);
  });

  testWidgets('AT-02 (APP-20): dòng nhóm có nháy kép, không có avatar thành viên', (tester) async {
    await open(tester);

    expect(find.text('Nhóm “Nhóm Đi Đâu Đó” đã hoàn thành nhiệm vụ'), findsWidgets);
    expect(find.byType(GtAvatar), findsNothing);
  });

  testWidgets('AT-03 (APP-20): "Chia sẻ" mở bảng chia sẻ ảnh ngay, không hỏi xác nhận', (
    tester,
  ) async {
    await open(tester);

    await tester.runAsync(() async {
      await tester.tap(find.text('Chia sẻ'));
      // Dựng ảnh và ghi file là việc thật của máy, chờ ngoài đồng hồ giả
      for (var i = 0; i < 50 && share.shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await advance(tester);

    expect(share.shared.single.files!.single.mimeType, 'image/png');
    expect(find.text('Đồng ý'), findsNothing);
  });

  testWidgets('AT-04 (APP-20): "Xem hộ chiếu" mở APP-22', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Xem hộ chiếu'));

    expect(app.path, '/passport');
  });

  testWidgets('STT 5, 6 (APP-20): "Chia sẻ" và "Xem hộ chiếu" rộng hết màn hình, không cắt chữ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);

    for (final label in ['Chia sẻ', 'Xem hộ chiếu']) {
      final button = find.ancestor(of: find.text(label), matching: find.byType(GtButton));
      expect(tester.getSize(button).width, greaterThan(300), reason: label);
      expect(tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines, isFalse);
    }
  });

  testWidgets('AT-05 (APP-20): "Về trang chủ" hoặc Back đều về APP-07', (tester) async {
    var app = await open(tester);
    await tapAndAdvance(tester, find.text('Về trang chủ'));
    expect(app.path, '/home');

    await tester.pumpWidget(const SizedBox());
    app = await open(tester);
    await tester.binding.handlePopRoute();
    await advance(tester);
    expect(app.path, '/home');
  });
}
