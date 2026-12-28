import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:gotogether/features/checkins/presentation/screens/app20_done_screen.dart';
import 'package:gotogether/features/checkins/presentation/widgets/stamp_badge.dart';
import 'package:gotogether/features/missions/data/missions_api.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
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
  late GtDifficulty difficulty;
  StampIcon? stampIcon;

  setUpAll(() => SharePlatform.instance = share);

  setUp(() {
    share.shared.clear();
    difficulty = GtDifficulty.medium;
    stampIcon = null;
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
        difficulty: difficulty,
        points: 2,
        singlePoint: false,
        deadline: DateTime.utc(2026, 12, 27, 16, 59),
        groupStatus: MissionGroupStatus.completed,
        group: const MissionGroup(id: 3, name: 'Nhóm Đi Đâu Đó'),
        stampIcon: stampIcon,
      ),
    );
  });

  App20Args args() => App20Args(
    result: SubmitResult(
      completionId: 11,
      completedAt: DateTime(2026, 12, 20, 9),
      points: 2,
      memberCount: 3,
    ),
    photo: DualPhoto(path: photo.path, faceCount: 2, capturedAt: DateTime(2026, 12, 20, 9)),
    groupId: 3,
  );

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/done',
    screens: {'/done': App20DoneScreen(missionId: 5, args: args())},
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

  for (final (level, stamp) in [
    (GtDifficulty.easy, PassportDifficulty.easy),
    (GtDifficulty.medium, PassportDifficulty.medium),
    (GtDifficulty.hard, PassportDifficulty.hard),
  ]) {
    testWidgets('AT-06 (APP-20): nhiệm vụ ${level.label} có hình tem đúng độ khó, cả ảnh chia sẻ', (
      tester,
    ) async {
      difficulty = level;
      await open(tester);

      final badges = find.byType(StampBadge, skipOffstage: false);
      expect(badges, findsNWidgets(2));
      for (final badge in tester.widgetList<StampBadge>(badges)) {
        expect(badge.difficulty, stamp);
      }
      expect(
        find.descendant(
          of: badges,
          matching: find.byWidgetPredicate((w) => w is StampMotif && w.difficulty == stamp),
        ),
        findsNWidgets(2),
      );
    });
  }

  testWidgets('AT-09 (APP-20): hình tem của nhiệm vụ có ở con tem và ảnh chia sẻ', (tester) async {
    stampIcon = const StampIcon(key: 'bowl');
    await open(tester);

    final badges = tester.widgetList<StampBadge>(find.byType(StampBadge, skipOffstage: false));
    expect(badges.map((b) => b.icon), [stampIcon, stampIcon]);
    expect(find.byType(StampMotif, skipOffstage: false), findsNothing);
  });

  testWidgets('AT-07 (APP-20): máy bật giảm chuyển động thì hiện luôn con tem', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [missionsApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: GtTheme.light(),
          home: App20DoneScreen(missionId: 5, args: args()),
        ),
      ),
    );

    // Ngay khung hình đầu, chưa cho thời gian trôi
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.byType(StampBadge), matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 1);
    await advance(tester);
  });

  testWidgets('AT-08 (APP-20): thẻ ảnh kép là nút, bấm mở chi tiết tem', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await open(tester);

    final card = find.bySemanticsLabel(RegExp('^Xem chi tiết tem'));
    expect(tester.getSemantics(card), isSemantics(isButton: true, hasTapAction: true));
    await tapAndAdvance(tester, card);
    expect(app.path, '/missions/5/stamp');
    semantics.dispose();
  });
}
