import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('GtButton hiện nhãn và gọi onPressed', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(wrap(GtButton(label: 'Đăng nhập', onPressed: () => tapped++)));
    expect(find.text('Đăng nhập'), findsOneWidget);
    await tester.tap(find.text('Đăng nhập'));
    expect(tapped, 1);
  });

  testWidgets('GtButton cao 56', (tester) async {
    await tester.pumpWidget(wrap(GtButton(label: 'Tiếp tục', onPressed: () {})));
    expect(tester.getSize(find.byType(GtButton)).height, 56);
  });

  testWidgets('GtButton loading không bấm được', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      wrap(GtButton(label: 'Gửi', isLoading: true, onPressed: () => tapped++)),
    );
    await tester.tap(find.byType(GtButton));
    expect(tapped, 0);
  });

  double contrast(Color a, Color b) {
    final (x, y) = (a.computeLuminance(), b.computeLuminance());
    return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
  }

  for (final design in GtDesign.values) {
    testWidgets('Chữ nút chính đạt tương phản 4,5:1 ở bộ ${design.name}, kể cả khi nhấn', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GtTheme.of(design),
          home: Scaffold(
            body: GtButton(label: 'Check-in', onPressed: () {}),
          ),
        ),
      );
      final text = tester.widget<Text>(find.text('Check-in')).style!.color!;
      Color background() {
        final box = tester.widget<AnimatedContainer>(
          find.descendant(of: find.byType(GtButton), matching: find.byType(AnimatedContainer)),
        );
        return (box.decoration! as BoxDecoration).color!;
      }

      final normal = background();
      expect(contrast(text, normal), greaterThanOrEqualTo(4.5));
      final press = await tester.startGesture(tester.getCenter(find.byType(GtButton)));
      await tester.pump(const Duration(milliseconds: 200));
      expect(background(), isNot(normal));
      expect(contrast(text, background()), greaterThanOrEqualTo(4.5));
      await press.up();
      await tester.pump(const Duration(milliseconds: 200));
    });
  }

  testWidgets('nút chữ trong cột kéo hết bề ngang thì nhãn nằm giữa', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GtTheme.light(),
        home: Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [GtButton.ghost(label: 'Để sau', onPressed: () {})],
          ),
        ),
      ),
    );
    final screen = tester.getRect(find.byType(Scaffold));
    expect(
      tester.getCenter(find.text('Để sau')).dx,
      moreOrLessEquals(screen.center.dx, epsilon: 1),
    );
  });
}
