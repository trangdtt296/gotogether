import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) => MaterialApp(
    theme: theme ?? GtTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  group('Token', () {
    test('Màu, khoảng cách, thời lượng sinh từ contracts/design/tokens.json', () {
      expect(GtColors.light.surfacePage, const Color(0xFFFFF8EE));
      expect(GtColors.dark.surfacePage, const Color(0xFF141A2E));
      expect(GtColors.light.surfaceScrim, const Color(0xCC1E2A4A));
      expect(GtSpace.s4, 16);
      expect(GtRadius.lg, 20);
      expect(GtDurations.base, const Duration(milliseconds: 220));
    });

    testWidgets('Bộ giao diện đổi màu chính, giữ màu trạng thái', (tester) async {
      for (final design in GtDesign.values) {
        late GtColors c;
        await tester.pumpWidget(
          Theme(
            data: GtTheme.of(design),
            child: Builder(
              builder: (context) {
                c = context.gt;
                return const SizedBox();
              },
            ),
          ),
        );
        // Bộ nền tối dùng màu trạng thái của bản tối
        final base = design.brightness == Brightness.dark ? GtColors.dark : GtColors.light;
        expect(c.action, design.colors.action);
        expect(c.dangerText, base.dangerText);
        expect(c.diffHardTint, base.diffHardTint);
      }
      expect(
        GtDesign.values.map((d) => d.colors.action).toSet(),
        hasLength(GtDesign.values.length),
      );
    });

    testWidgets('context.gt đọc theo theme; ngoài GtTheme dùng bản sáng', (tester) async {
      final seen = <GtColors>[];
      Widget probe() => Builder(
        builder: (c) {
          seen.add(c.gt);
          return const SizedBox();
        },
      );
      // Không có GtTheme: dùng bản sáng
      await tester.pumpWidget(MaterialApp(home: probe()));
      expect(seen.last.action, GtColors.light.action);
      await tester.pumpWidget(wrap(probe(), theme: GtTheme.dark()));
      await tester.pumpAndSettle(); // AnimatedTheme chuyển dần sang tối
      expect(seen.last.action.toARGB32(), GtColors.dark.action.toARGB32());
    });
  });

  group('GtButton', () {
    testWidgets('Ghost cao 44', (tester) async {
      await tester.pumpWidget(wrap(GtButton.ghost(label: 'Bỏ qua', onPressed: () {})));
      expect(tester.getSize(find.byType(GtButton)).height, GtSize.controlSm);
    });

    testWidgets('Loading hiện spinner, vẫn giữ nhãn cho trình đọc màn hình', (tester) async {
      await tester.pumpWidget(wrap(GtButton(label: 'Gửi', isLoading: true, onPressed: () {})));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Gửi'), findsOneWidget);
    });
  });

  group('GtTextField', () {
    testWidgets('Nhãn ở trên ô, lỗi kèm icon cảnh báo', (tester) async {
      await tester.pumpWidget(
        wrap(const GtTextField(label: 'Email', errorText: 'Email không hợp lệ')),
      );
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Email không hợp lệ'), findsOneWidget);
      expect(
        find.byWidgetPredicate((w) => w is GtIcon && w.name == GtIconName.warning),
        findsOneWidget,
      );
    });

    testWidgets('Mật khẩu có nút icon con mắt ẩn / hiện', (tester) async {
      Finder icon(GtIconName name) => find.byWidgetPredicate((w) => w is GtIcon && w.name == name);
      await tester.pumpWidget(wrap(const GtTextField(label: 'Mật khẩu', isPassword: true)));
      expect(find.bySemanticsLabel('Hiện mật khẩu'), findsOneWidget);
      await tester.tap(icon(GtIconName.eye));
      await tester.pumpAndSettle();
      expect(icon(GtIconName.eyeOff), findsOneWidget);
      expect(find.bySemanticsLabel('Ẩn mật khẩu'), findsOneWidget);
    });
  });

  testWidgets('GtOtpField gọi onCompleted khi đủ 6 số', (tester) async {
    String? done;
    await tester.pumpWidget(wrap(GtOtpField(onCompleted: (v) => done = v)));
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(done, '123456');
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('GtCheckbox không chọn sẵn, bấm nhãn để chọn (QĐ-45)', (tester) async {
    var value = false;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => GtCheckbox(
            value: value,
            onChanged: (v) => setState(() => value = v),
            label: const Text('Tôi đồng ý điều khoản'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tôi đồng ý điều khoản'));
    await tester.pump();
    expect(value, isTrue);
    expect(tester.getSize(find.byType(GtCheckbox)).height, greaterThanOrEqualTo(44));
  });

  testWidgets('GtDifficultyBadge có chữ độ khó, không chỉ màu', (tester) async {
    await tester.pumpWidget(wrap(const GtDifficultyBadge(difficulty: GtDifficulty.hard)));
    expect(find.bySemanticsLabel('Độ khó Khó'), findsOneWidget);
  });

  testWidgets('GtCountBadge tối đa 9+', (tester) async {
    await tester.pumpWidget(wrap(const GtCountBadge(count: 12)));
    expect(find.text('9+'), findsOneWidget);
  });

  testWidgets('showGtDialog trả true khi bấm nút chính', (tester) async {
    bool? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showGtDialog(
              context,
              title: 'Rời nhóm?',
              body: 'Bạn sẽ không thấy nhiệm vụ của nhóm nữa.',
              confirmLabel: 'Rời nhóm',
              cancelLabel: 'Ở lại',
              destructive: true,
            ),
            child: const Text('Mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    expect(find.text('Rời nhóm?'), findsOneWidget);
    await tester.tap(find.text('Rời nhóm'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('GtBottomNav: bấm tab gọi onTap, hiện số đếm', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: GtBottomNav(
            currentIndex: 0,
            onTap: (i) => index = i,
            items: const [
              GtBottomNavItem(icon: GtIconName.home, label: 'Tuần này'),
              GtBottomNavItem(icon: GtIconName.group, label: 'Nhóm', badgeCount: 3),
            ],
          ),
        ),
      ),
    );
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Nhóm'));
    expect(index, 1);
  });

  testWidgets('GtBanner có icon, chữ và nút hành động', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      wrap(
        GtBanner(
          tone: GtTone.danger,
          message: 'Mất kết nối mạng',
          actionLabel: 'Thử lại',
          onAction: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Thử lại'));
    expect(retried, isTrue);
    expect(find.byType(GtIcon), findsOneWidget);
  });

  testWidgets('GtCountdownRing ≤ 10 giây dùng danger-text', (tester) async {
    await tester.pumpWidget(
      wrap(
        const GtCountdownRing(
          remaining: Duration(seconds: 8),
          total: Duration(minutes: 2),
          caption: 'Gửi ngay',
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('00:08'));
    expect(text.style?.color, GtColors.light.dangerText);
  });
}
