import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      GtFonts.display,
    )..addFont(rootBundle.load('assets/fonts/Nunito-Black.ttf'))).load();
  });

  for (final city in ['Hà Nội', 'Quảng Trị', 'Hồ Chí Minh']) {
    testWidgets('AT-16 (APP-22): 3 loại tem $city có cỡ chữ bằng nhau', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GtTheme.light(),
          home: Row(
            children: [
              for (final d in PassportDifficulty.values)
                StampMark(
                  difficulty: d,
                  size: 84,
                  kind: PassportCell.stamped,
                  city: city,
                  caption: '28.12.2026',
                ),
            ],
          ),
        ),
      );

      // Cỡ chữ thật trên màn hình, đã tính phần thu nhỏ và góc nghiêng
      List<double> sizes(String text) => [
        for (final e in find.text(text).evaluate())
          () {
            final m = (e.renderObject! as RenderBox).getTransformTo(null).storage;
            return (e.widget as Text).style!.fontSize! * math.sqrt(m[0] * m[0] + m[1] * m[1]);
          }(),
      ];
      for (final text in [city.toUpperCase(), '28.12.2026']) {
        final all = sizes(text);
        expect(all, hasLength(3));
        for (final size in all) {
          expect(size, moreOrLessEquals(all.first, epsilon: 0.01));
        }
      }
    });
  }
}
