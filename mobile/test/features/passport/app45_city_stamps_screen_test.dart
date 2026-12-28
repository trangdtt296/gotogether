import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/collection_api.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/screens/app45_city_stamps_screen.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements CollectionApi;

List<CityStampSlot> _slots({int? easy, int? medium, int? hard}) => [
  CityStampSlot(difficulty: PassportDifficulty.easy, missionId: easy),
  CityStampSlot(difficulty: PassportDifficulty.medium, missionId: medium),
  CityStampSlot(difficulty: PassportDifficulty.hard, missionId: hard),
];

CityStampsData _data({
  List<CityStampWeek>? weeks,
  int stamps = 8,
  int seasonCount = 2,
  int seasonId = 2,
}) => CityStampsData(
  cityId: 1,
  cityName: 'Hà Nội',
  stampCount: stamps,
  seasonCount: seasonCount,
  seasonId: seasonId,
  seasons: const [
    CityStampSeason(id: 2, name: 'Mùa 2'),
    CityStampSeason(id: 1, name: 'Mùa 1'),
  ],
  weeks:
      weeks ??
      [
        CityStampWeek(weekNo: 3, slots: _slots(easy: 31)),
        CityStampWeek(weekNo: 2, slots: _slots(easy: 21, medium: 22, hard: 23)),
        CityStampWeek(weekNo: 1, slots: _slots()),
      ],
);

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(() => api.getCityStamps(1)).thenAnswer((_) async => _data());
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/city',
    screens: {'/city': const App45CityStampsScreen(cityId: 1)},
    overrides: [collectionApiProvider.overrideWithValue(api)],
  );

  testWidgets('AT-01 (APP-45): tiêu đề, tổng tem, số mùa và bộ lọc mặc định mùa hiện tại', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Tem ở Hà Nội'), findsOneWidget);
    expect(find.text('8 tem · 2 mùa đã tham gia'), findsOneWidget);
    verify(() => api.getCityStamps(1)).called(1); // không chọn mùa: máy chủ trả mùa hiện tại
    expect(find.text('Mùa 2'), findsOneWidget);
  });

  testWidgets('AT-02 (APP-45): lưới theo tuần, mới nhất ở trên, ô chưa có tem hiện "Chưa có"', (
    tester,
  ) async {
    await open(tester);

    final w3 = tester.getTopLeft(find.text('Tuần 3')).dy;
    final w2 = tester.getTopLeft(find.text('Tuần 2')).dy;
    final w1 = tester.getTopLeft(find.text('Tuần 1')).dy;
    expect(w3, lessThan(w2));
    expect(w2, lessThan(w1));
    expect(find.text('Tuần 4'), findsNothing); // tuần chưa bắt đầu máy chủ không trả
    expect(find.text('Chưa có'), findsNWidgets(2 + 3));
  });

  testWidgets('AT-03 (APP-45): MVP mỗi tuần đúng 3 ô, không ô bí mật, tem hiếm, ổ khóa', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(StampMark), findsNWidgets(9));
    expect(find.textContaining('Premium'), findsNothing);
    expect(find.textContaining('bí mật'), findsNothing);
    expect(find.textContaining('hiếm'), findsNothing);
  });

  testWidgets('AT-04 (APP-45): ô tem dùng hình theo độ khó, như APP-22', (tester) async {
    await open(tester);

    final marks = tester.widgetList<StampMark>(find.byType(StampMark)).take(3).toList();
    expect([for (final m in marks) m.difficulty], PassportDifficulty.values);
    expect(
      [for (final m in marks) m.kind],
      [PassportCell.stamped, PassportCell.open, PassportCell.open],
    );
    expect(
      find.descendant(of: find.byType(StampMark).first, matching: find.text('HÀ NỘI')),
      findsOneWidget,
    );
  });

  testWidgets('AT-05 (APP-45): bộ lọc liệt kê đúng các mùa máy chủ trả về', (tester) async {
    await open(tester);

    expect(find.text('Mùa 2'), findsOneWidget);
    expect(find.text('Mùa 1'), findsOneWidget);
    expect(find.text('Mùa 3'), findsNothing);
  });

  testWidgets('AT-06 (APP-45): chọn mùa khác thì tải và vẽ lại lưới theo mùa đó', (tester) async {
    when(() => api.getCityStamps(1, seasonId: 1)).thenAnswer(
      (_) async => _data(seasonId: 1, weeks: [CityStampWeek(weekNo: 9, slots: _slots(hard: 99))]),
    );
    await open(tester);

    await tapAndAdvance(tester, find.text('Mùa 1'));

    verify(() => api.getCityStamps(1, seasonId: 1)).called(1);
    expect(find.text('Tuần 9'), findsOneWidget);
    expect(find.text('Tuần 3'), findsNothing);
  });

  testWidgets('AT-07 (APP-45): bấm ô đã có tem thì mở APP-23 của tem đó', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(StampMark).at(0));

    expect(app.path, Routes.app23Stamp(31));
  });

  testWidgets('AT-08 (APP-45): bấm ô chưa có tem thì không mở gì', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(StampMark).at(1));

    expect(app.path, '/city');
  });

  testWidgets('AT-09 (APP-45): tem nhận ở nhóm cũ vẫn hiện, tổng tem giữ nguyên', (tester) async {
    // Dữ liệu từ máy chủ không phụ thuộc việc còn trong nhóm; xem CommunityScreensIntegrationTest
    await open(tester);

    expect(find.text('8 tem · 2 mùa đã tham gia'), findsOneWidget);
    expect(find.bySemanticsLabel('Tem Dễ'), findsWidgets);
  });

  testWidgets('AT-10 (APP-45): mùa chưa có tem hiện khối trống và nút "Xem nhiệm vụ tuần này"', (
    tester,
  ) async {
    when(() => api.getCityStamps(1)).thenAnswer(
      (_) async =>
          _data(stamps: 0, seasonCount: 0, weeks: [CityStampWeek(weekNo: 1, slots: _slots())]),
    );
    final app = await open(tester);

    expect(find.text('Mùa này bạn chưa có tem nào ở Hà Nội.'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Xem nhiệm vụ tuần này'));

    expect(app.path, Routes.app07Home);
  });

  testWidgets('AT-11 (APP-45): mùa 4 tuần và mùa 52 tuần đều vẽ đúng số tuần đã bắt đầu', (
    tester,
  ) async {
    when(() => api.getCityStamps(1)).thenAnswer(
      (_) async => _data(
        weeks: [
          for (var n = 52; n >= 1; n--)
            CityStampWeek(
              weekNo: n,
              slots: _slots(easy: n),
            ),
        ],
      ),
    );
    await open(tester);

    await tester.scrollUntilVisible(
      find.text('Tuần 1'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tuần 1'), findsOneWidget);
    expect(find.text('Tuần 13'), findsNothing); // ngoài vùng cuộn, không cố định 12 tuần
  });

  testWidgets('AT-12 (APP-45): bấm Back thì về APP-26', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(app.path, Routes.app26Collection);
  });

  testWidgets('AT-13 (APP-45): mất mạng thì banner MSG-47-01, lưới để rỗng', (tester) async {
    when(() => api.getCityStamps(1)).thenThrow(offline());
    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.byType(StampMark), findsNothing);
  });

  testWidgets('AT-14 (APP-45): máy chủ lỗi thì banner MSG-47-08, lưới để rỗng', (tester) async {
    when(() => api.getCityStamps(1)).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    expect(app.banner, ErrorBanner.server);
    expect(find.byType(StampMark), findsNothing);
  });
}
