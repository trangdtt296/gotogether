import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/settings/presentation/widgets/app42_design_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/screen_test_app.dart';

void main() {
  testWidgets('AT-26 (APP-42): đổi sang bộ nền tối thì nền bảng đang mở cũng đổi theo', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, ref, _) => MaterialApp(
            theme: GtTheme.of(ref.watch(appDesignProvider)),
            home: Builder(
              builder: (context) =>
                  GtButton(label: 'Mở', onPressed: () => unawaited(showDesignSheet(context))),
            ),
          ),
        ),
      ),
    );
    await tapAndAdvance(tester, find.text('Mở'));
    Color? background() => tester
        .widget<Material>(
          find.descendant(of: find.byType(BottomSheet), matching: find.byType(Material)).first,
        )
        .color;
    expect(background(), GtColors.light.surfaceCard);

    await tester.ensureVisible(find.text('Hoàng hôn'));
    await advance(tester);
    await tapAndAdvance(tester, find.text('Hoàng hôn'));

    expect(background(), GtDesign.dusk.colors.surfaceCard);
  });
}
