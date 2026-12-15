import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app46_group_picker_controller.dart';
import 'package:gotogether/features/home/presentation/widgets/group_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

MyGroup _group(int id, String name, String city, int done) => MyGroup(
  id: id,
  name: name,
  cityId: id,
  cityName: city,
  memberCount: 5,
  leader: false,
  weekCompletedCount: done,
  seasonPoints: 0,
);

void main() {
  Future<List<GroupPickResult?>> open(WidgetTester tester, {required bool canCreate}) async {
    final picks = <GroupPickResult?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupPickerListProvider.overrideWith(
            (ref) async => MyGroups(
              minMembers: 2,
              maxMembers: 10,
              groups: [
                _group(1, 'Mây Lang Thang', 'Hà Nội', 2),
                _group(2, 'Đi Là Chụp', 'Đà Nẵng', 0),
              ],
            ),
          ),
          groupPickerCanCreateProvider.overrideWith((ref) async => canCreate),
        ],
        child: MaterialApp(
          theme: GtTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async =>
                    picks.add(await showGroupPickerSheet(context, selectedGroupId: 1)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return picks;
  }

  testWidgets('AC-01 (APP-46): hiện thành phố, tiến độ tuần và trả về nhóm được bấm', (
    tester,
  ) async {
    final picks = await open(tester, canCreate: true);

    expect(find.text('Chọn nhóm'), findsOneWidget);
    expect(find.text('Hà Nội · Tuần này 2/3'), findsOneWidget);
    expect(find.text('Tạo nhóm ở thành phố khác'), findsOneWidget);

    await tester.tap(find.text('Đi Là Chụp'));
    await tester.pumpAndSettle();
    expect((picks.single! as GroupPicked).group.id, 2);
  });

  testWidgets('A1 (APP-46): hết thành phố trống thì ẩn dòng tạo nhóm', (tester) async {
    await open(tester, canCreate: false);

    expect(find.text('Tạo nhóm ở thành phố khác'), findsNothing);
  });
}
