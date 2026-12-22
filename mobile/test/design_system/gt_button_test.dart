import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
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
}
