// APP-07 với cỡ chữ hệ thống lớn: không tràn khung, không bẻ chữ, không cắt nhãn.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/presentation/widgets/group_cards.dart';
import 'package:gotogether/features/home/presentation/widgets/mission_section.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = ['Trang chủ', 'Nhóm', 'Hộ chiếu', 'Xếp hạng', 'Hồ sơ'];

void main() {
  // Đo bằng font thật: font mặc định của test rộng hơn nhiều nên báo tràn nhầm
  setUpAll(() async {
    for (final (family, file) in [
      (GtFonts.display, 'Nunito-Black.ttf'),
      (GtFonts.body, 'BeVietnamPro-Bold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file'))).load();
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('AT-08 (APP-07): cỡ chữ x$scale thì tiêu đề, đồng hồ, tiến độ, tab hiện đủ chữ', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: GtTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GtSpace.s6),
              child: Column(
                children: [
                  const WeekProgress(completedCount: 1, weekPoints: 1),
                  MissionSectionHeader(
                    weekEndsAt: DateTime.now().add(const Duration(days: 6, hours: 14, minutes: 5)),
                    clockOffset: Duration.zero,
                  ),
                ],
              ),
            ),
            bottomNavigationBar: GtBottomNav(
              items: [for (final t in _tabs) GtBottomNavItem(icon: GtIconName.group, label: t)],
              currentIndex: 0,
              onTap: (_) {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      for (final tab in _tabs) {
        expect(tester.renderObject<RenderParagraph>(find.text(tab)).didExceedMaxLines, isFalse);
      }
      // Tiêu đề không bị ép thành cột chữ hẹp
      expect(tester.getSize(find.text('Nhiệm vụ tuần này')).width, greaterThan(150));
      // Nền đồng hồ cao hơn chữ bên trong
      final chip = tester.getSize(find.byType(WeekCountdownChip));
      expect(chip.height, greaterThan(tester.getSize(find.textContaining('Còn 6 ngày')).height));
    });
  }

  testWidgets('Nhãn độ khó cao theo cỡ chữ hệ thống, không cắt chữ', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: GtTheme.light(),
        home: const Center(child: GtDifficultyBadge(difficulty: GtDifficulty.medium)),
      ),
    );
    final badge = tester.getSize(find.byType(GtDifficultyBadge));
    expect(badge.height, greaterThan(tester.getSize(find.text('Vừa')).height));
  });
}
