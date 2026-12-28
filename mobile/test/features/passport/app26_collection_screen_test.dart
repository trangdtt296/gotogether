import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/collection_api.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/screens/app26_collection_screen.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_picture.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:material_ui/material_ui.dart';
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
  String? posterSeason;

  setUp(() {
    posterSeason = null;
    api = _Api();
    when(api.getCollection).thenAnswer((_) async => _data);
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/collection',
    screens: {'/collection': const App26CollectionScreen()},
    routes: [
      GoRoute(
        path: Routes.app25PosterPattern,
        builder: (_, state) {
          posterSeason = state.uri.queryParameters['season'];
          return const SizedBox();
        },
      ),
    ],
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

  testWidgets('STT 5 (APP-26): không có thành phố đủ tem thì không có nút "Poster mùa của tôi"', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Poster mùa của tôi'), findsNothing);
  });

  testWidgets('STT 5 (APP-26): một thành phố đủ tem thì mở thẳng APP-25 của thành phố và mùa đó', (
    tester,
  ) async {
    when(api.getCollection).thenAnswer(
      (_) async => _data.copyWith(
        posterCities: const [CollectionPosterCity(cityId: 1, name: 'Hà Nội', seasonId: 4)],
      ),
    );
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Poster mùa của tôi'));

    expect(app.path, '/cities/1/poster');
    expect(posterSeason, '4');
  });

  testWidgets('STT 5 (APP-26): nhiều thành phố đủ tem thì chọn thành phố trước rồi mở APP-25', (
    tester,
  ) async {
    when(api.getCollection).thenAnswer(
      (_) async => _data.copyWith(
        posterCities: const [
          CollectionPosterCity(cityId: 1, name: 'Hà Nội', seasonId: 4),
          CollectionPosterCity(cityId: 3, name: 'Đà Nẵng', seasonId: 9),
        ],
      ),
    );
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Poster mùa của tôi'));
    expect(find.text('Chọn thành phố'), findsOneWidget);
    expect(app.path, '/collection');
    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Đà Nẵng'));

    expect(app.path, '/cities/3/poster');
    expect(posterSeason, '9');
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

  testWidgets(
    'AT-07 (APP-26): huy hiệu có hình thì hiện hình đó, không có thì biểu tượng theo mã',
    (tester) async {
      when(api.getCollection).thenAnswer(
        (_) async => _data.copyWith(
          badges: [
            ..._data.badges,
            const CollectionBadge(
              code: 'CUSTOM_1',
              name: 'Mọt cà phê',
              description: 'Có 5 tem',
              earned: false,
              progress: 2,
              target: 5,
              icon: StampIcon(key: 'coffee'),
            ),
          ],
        ),
      );
      await open(tester);

      final pictures = tester.widgetList<StampPicture>(find.byType(StampPicture));
      expect([for (final p in pictures) p.icon?.key], [null, null, 'coffee']);
      expect(find.byType(SvgPicture), findsWidgets);
      expect(find.byType(StampMotif), findsNothing);
    },
  );
}
