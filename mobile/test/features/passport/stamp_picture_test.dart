import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, StampIcon? icon) => tester.pumpWidget(
  MaterialApp(
    theme: GtTheme.light(),
    home: Center(
      child: StampMark(
        difficulty: PassportDifficulty.hard,
        size: 160,
        kind: PassportCell.stamped,
        city: 'Đà Nẵng',
        icon: icon,
      ),
    ),
  ),
);

void main() {
  testWidgets('AT-17 (APP-22): tem hiện hình của nhiệm vụ, tô màu theo độ khó', (tester) async {
    await _pump(tester, const StampIcon(key: 'dragon-bridge'));
    await tester.pumpAndSettle();

    final ink = tester.element(find.byType(StampMark)).gt.diffHardText;
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(picture.colorFilter, ColorFilter.mode(ink, BlendMode.srcIn));
    expect(find.byType(StampMotif), findsNothing);
  });

  testWidgets('AT-17 (APP-22): hình admin tải lên cũng tô theo độ khó', (tester) async {
    await _pump(tester, const StampIcon(key: 'u-1', imageUrl: 'https://cdn.test/a.png'));

    final ink = tester.element(find.byType(StampMark)).gt.diffHardText;
    final picture = tester.widget<Image>(find.byType(Image));
    expect(picture.color, ink);
    expect(picture.colorBlendMode, BlendMode.srcIn);
  });

  for (final (name, icon) in const [
    ('nhiệm vụ không chọn hình', null),
    ('bản app cũ chưa có hình', StampIcon(key: 'hinh-moi')),
    ('hình tải lỗi', StampIcon(key: 'u-1', imageUrl: 'https://cdn.test/a.png')),
  ]) {
    testWidgets('AT-18 (APP-22): $name thì dùng hình theo độ khó', (tester) async {
      await _pump(tester, icon);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.byType(StampMotif), findsOneWidget);
    });
  }

  test('BR-06 (ADM-20): mọi hình có sẵn đều đóng gói trong app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(GtStampAssets.byKey, hasLength(30));
    for (final asset in GtStampAssets.byKey.values) {
      expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(100));
    }
  });

  test('BR-09 (ADM-04): đọc hình tem máy chủ trả ở mọi màn có tem', () {
    const json = {'key': 'u-1', 'imageUrl': 'https://cdn.test/a.png'};
    const icon = StampIcon(key: 'u-1', imageUrl: 'https://cdn.test/a.png');
    expect(
      PassportStamp.fromJson({'missionId': 1, 'awardedAt': '2026-12-28T00:00:00Z', 'icon': json})
          .icon,
      icon,
    );
    expect(CityStampSlot.fromJson({'difficulty': 'EASY', 'missionId': 1, 'icon': json}).icon, icon);
    expect(
      MissionDetail.fromJson({
        'id': 1,
        'cityId': 1,
        'cityName': 'Huế',
        'title': 'Ăn bún',
        'description': '',
        'difficulty': 'EASY',
        'points': 1,
        'singlePoint': false,
        'deadline': '2026-12-28T00:00:00Z',
        'groupStatus': 'READY',
        'stampIcon': json,
      }).stampIcon,
      icon,
    );
  });
}
