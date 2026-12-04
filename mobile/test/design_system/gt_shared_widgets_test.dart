import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    theme: GtTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  group('GtTextLink', () {
    testWidgets('Bấm cả dòng (có prefix) đều gọi onTap, vùng chạm ≥ 48', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(GtTextLink(prefix: 'Đã có tài khoản? ', label: 'Đăng nhập', onTap: () => taps++)),
      );
      await tester.tap(find.byType(GtTextLink));
      expect(taps, 1);
      expect(tester.getSize(find.byType(GtTextLink)).height, greaterThanOrEqualTo(GtSize.touchMin));
    });

    testWidgets('onTap null thì không bấm được', (tester) async {
      await tester.pumpWidget(wrap(const GtTextLink(label: 'Gửi lại mã', onTap: null)));
      final ink = tester.widget<InkWell>(find.byType(InkWell));
      expect(ink.onTap, isNull);
    });
  });

  group('GtLinkedText', () {
    testWidgets('Cụm gạch chân gọi đúng hàm của nó', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        wrap(
          GtLinkedText(
            parts: [
              const GtTextPart('Tôi đồng ý với '),
              GtTextPart.link('Điều khoản', () => opened++),
            ],
          ),
        ),
      );
      expect(find.textContaining('Tôi đồng ý với Điều khoản', findRichText: true), findsOneWidget);
      await tester.tapOnText(find.textRange.ofSubstring('Điều khoản'));
      expect(opened, 1);
    });
  });

  group('GtInlineError', () {
    testWidgets('Hiện nội dung lỗi kèm icon', (tester) async {
      await tester.pumpWidget(wrap(const GtInlineError(message: 'Bạn gửi quá nhiều lần')));
      expect(find.text('Bạn gửi quá nhiều lần'), findsOneWidget);
      expect(find.byType(GtIcon), findsOneWidget);
    });
  });

  group('showGtToast', () {
    tearDown(GtToasts.instance.clear);

    testWidgets(
      'Toast mới nằm trên cùng, đẩy toast cũ xuống; mỗi toast tự ẩn theo thời gian riêng',
      (tester) async {
        await tester.pumpWidget(
          wrap(const Align(alignment: Alignment.topCenter, child: GtToastStack())),
        );

        showGtToast('Toast 1');
        await tester.pump(const Duration(seconds: 1));
        showGtToast('Toast 2');
        await tester.pumpAndSettle();

        expect(find.text('Toast 1'), findsOneWidget);
        expect(find.text('Toast 2'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Toast 2')).dy,
          lessThan(tester.getTopLeft(find.text('Toast 1')).dy),
        );

        // Toast 1 hết 3 giây trước, toast 2 vẫn còn
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.text('Toast 1'), findsNothing);
        expect(find.text('Toast 2'), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.text('Toast 2'), findsNothing);
      },
    );

    test('Hiện tối đa 3 toast, quá thì bỏ toast cũ nhất', () {
      for (var i = 1; i <= 4; i++) {
        showGtToast('Toast $i');
      }
      expect(GtToasts.instance.value.map((t) => t.message), ['Toast 4', 'Toast 3', 'Toast 2']);
    });
  });
}
