// Hai nút cạnh nhau không bao giờ cắt nhãn (APP-07, 11, 16, 22, 23, 25, 42).
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Đo bằng font thật: font mặc định của test rộng hơn nhiều
  setUpAll(() async {
    await (FontLoader(
      GtFonts.display,
    )..addFont(rootBundle.load('assets/fonts/Nunito-Black.ttf'))).load();
  });

  Future<void> pump(WidgetTester tester, double width, GtButton first, GtButton second) =>
      tester.pumpWidget(
        MaterialApp(
          theme: GtTheme.light(),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width,
                child: GtButtonPair(first: first, second: second),
              ),
            ),
          ),
        ),
      );

  GtButton create({bool loading = false}) => GtButton(
    label: 'Tạo nhóm',
    icon: GtIconName.plus,
    compact: true,
    isLoading: loading,
    onPressed: () {},
  );
  GtButton join({bool loading = false}) => GtButton.secondary(
    label: 'Nhập mã nhóm',
    compact: true,
    isLoading: loading,
    onPressed: () {},
  );

  bool sideBySide(WidgetTester tester) =>
      tester.getTopLeft(find.byType(GtButton).first).dy ==
      tester.getTopLeft(find.byType(GtButton).last).dy;

  // 264: khung nút trong thẻ APP-07 / màn trống APP-11 trên máy rộng 360
  for (final scale in [1.0, 1.3, 2.0]) {
    for (var width = 264.0; width <= 400; width += 8) {
      testWidgets('khung $width, chữ x$scale: nhãn hiện đủ, không tràn', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, width, create(), join());

        expect(tester.takeException(), isNull);
        for (final label in ['Tạo nhóm', 'Nhập mã nhóm']) {
          final text = tester.renderObject<RenderParagraph>(find.text(label));
          expect(text.didExceedMaxLines, isFalse, reason: label);
          // Cỡ chữ thường: luôn gọn trong một dòng
          if (scale == 1) expect(text.size.height, lessThan(30), reason: label);
        }
      });
    }
  }

  testWidgets('đủ chỗ thì cạnh nhau, hẹp thì xếp dọc và nút chính ở trên', (tester) async {
    await pump(tester, 400, join(), create());
    expect(sideBySide(tester), isTrue);

    await pump(tester, 264, join(), create());
    expect(sideBySide(tester), isFalse);
    expect(
      tester.getTopLeft(find.text('Tạo nhóm')).dy,
      lessThan(tester.getTopLeft(find.text('Nhập mã nhóm')).dy),
    );
  });

  testWidgets('đang tải thì không đổi cách xếp', (tester) async {
    await pump(tester, 264, create(loading: true), join(loading: true));
    expect(sideBySide(tester), isFalse);
  });
}
