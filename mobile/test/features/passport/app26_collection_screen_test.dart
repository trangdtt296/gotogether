import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/features/passport/data/collection_api.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:gotogether/features/passport/presentation/screens/app26_collection_screen.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements CollectionApi;

final _data = CollectionData(
  stampCount: 7,
  rareStampCount: 0,
  cityCount: 2,
  approvedProposalCount: 1,
  cities: const [
    CollectionCity(cityId: 1, name: 'Hà Nội', stampCount: 6, percent: 100),
    CollectionCity(cityId: 3, name: 'Đà Nẵng', stampCount: 1, percent: 17),
  ],
  badges: [
    CollectionBadge(
      code: 'FIRST_TRIP',
      name: 'Chuyến đi đầu tiên',
      description: 'Nhận con tem đầu tiên.',
      earned: true,
      progress: 1,
      target: 1,
      awardedAt: DateTime.utc(2026, 12, 1, 3),
    ),
    const CollectionBadge(
      code: 'GUIDE',
      name: 'Người dẫn đường',
      description: 'Có 5 đề xuất được duyệt.',
      earned: false,
      progress: 1,
      target: 5,
    ),
  ],
);

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(api.getCollection).thenAnswer((_) async => _data);
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/collection',
    screens: {'/collection': const App26CollectionScreen()},
    overrides: [
      collectionApiProvider.overrideWithValue(api),
      meOverviewProvider.overrideWith(
        (ref) async =>
            MeOverview(joinedAt: DateTime.utc(2026), displayName: 'Minh Anh', groupCount: 2),
      ),
    ],
  );

  testWidgets('AT-01 (APP-26): tên, số nhóm, 3 ô số (không có tem hiếm), tem theo thành phố', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('Thành viên của 2 nhóm'), findsOneWidget);
    for (final label in ['Tem', 'Thành phố', 'Đề xuất duyệt']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Tem hiếm'), findsNothing);
    expect(find.text('Hà Nội'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
  });

  testWidgets('AT-02 (APP-26): bấm thành phố đã có tem mở APP-45', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Hà Nội'));

    expect(app.path, '/me/collection/cities/1');
  });

  testWidgets('AT-03 (APP-26): bấm huy hiệu xem điều kiện, ngày đạt hoặc tiến độ', (tester) async {
    await open(tester);
    expect(find.text('Săn tem hiếm'), findsNothing);

    await tapAndAdvance(tester, find.text('Chuyến đi đầu tiên'));
    expect(find.text('Nhận con tem đầu tiên.'), findsOneWidget);
    expect(find.text('Đạt ngày 01/12/2026'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await advance(tester);

    await tapAndAdvance(tester, find.text('Người dẫn đường'));
    expect(find.text('Tiến độ 1/5'), findsOneWidget);
  });
}
