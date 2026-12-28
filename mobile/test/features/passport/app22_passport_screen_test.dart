import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/passport_api.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/screens/app22_passport_screen.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_mark.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements PassportApi;

PassportSlot _slot(PassportDifficulty d, {int? stamp, int? mission}) => PassportSlot(
  difficulty: d,
  missionId: mission,
  stamp: stamp == null ? null : PassportStamp(missionId: stamp, awardedAt: DateTime(2026, 12, 14)),
);

PassportWeek _week(int no, PassportWeekStatus status, {int? stamp, int? mission}) => PassportWeek(
  weekNo: no,
  status: status,
  slots: [
    _slot(PassportDifficulty.easy, stamp: stamp),
    _slot(PassportDifficulty.medium, mission: mission),
    _slot(PassportDifficulty.hard),
  ],
);

PassportData _data({
  int stampCount = 1,
  bool hasGroup = true,
  int seasonId = 2,
  List<PassportWeek>? weeks,
}) => PassportData(
  displayName: 'Minh Anh',
  cityId: 1,
  cities: const [
    PassportOption(id: 1, name: 'Hà Nội'),
    PassportOption(id: 2, name: 'Đà Nẵng'),
  ],
  seasons: const [
    PassportOption(id: 2, name: 'Mùa 2'),
    PassportOption(id: 1, name: 'Mùa 1'),
  ],
  seasonId: seasonId,
  weekCount: 4,
  currentWeekNo: 3,
  stampCount: stampCount,
  hasGroup: hasGroup,
  weeks:
      weeks ??
      [
        _week(4, PassportWeekStatus.future),
        _week(3, PassportWeekStatus.current, mission: 8),
        _week(2, PassportWeekStatus.past),
        _week(1, PassportWeekStatus.past, stamp: 5),
      ],
);

void main() {
  // Font thật để đo đúng độ rộng chữ
  setUpAll(() async {
    for (final (family, file) in [
      (GtFonts.display, 'Nunito-Black.ttf'),
      (GtFonts.body, 'BeVietnamPro-Bold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file'))).load();
    }
  });

  late _Api api;

  setUp(() => api = _Api());

  void serve(PassportData data) => when(
    () => api.getPassport(
      cityId: any(named: 'cityId'),
      seasonId: any(named: 'seasonId'),
    ),
  ).thenAnswer((_) async => data);

  Future<ScreenTestApp> open(WidgetTester tester, {GtDesign design = GtDesign.sunset}) =>
      openScreenApp(
        tester,
        design: design,
        location: '/passport',
        screens: {'/passport': const App22PassportScreen()},
        overrides: [passportApiProvider.overrideWithValue(api)],
      );

  testWidgets('AT-01 (APP-22): có tên, số tem, tuần hiện tại; tuần mới nhất ở trên, mỗi tuần '
      '3 ô, không có tem hiếm', (tester) async {
    serve(_data());

    await open(tester);

    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('3/4'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Tuần 2')).dy,
      lessThan(tester.getTopLeft(find.text('Tuần 1')).dy),
    );
    expect(find.byType(StampMark), findsNWidgets(12));
    expect(find.textContaining('hiếm'), findsNothing);
  });

  testWidgets('AT-02 (APP-22): ô đã làm có tem, ô đã qua ghi "Chưa hoàn thành", tuần này có nhãn, '
      'tuần chưa tới có ổ khóa', (tester) async {
    serve(_data());

    await open(tester);

    expect(find.bySemanticsLabel('Tem Dễ'), findsOneWidget);
    expect(find.text('Chưa hoàn thành'), findsNWidgets(5));
    expect(find.text(' (tuần này)'), findsOneWidget);
    Finder cell(String label) =>
        find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
    Finder icon(GtIconName name) => find.byWidgetPredicate((w) => w is GtIcon && w.name == name);
    for (final name in ['Dễ', 'Vừa', 'Khó']) {
      final upcoming = cell('Ô $name chưa tới');
      expect(find.descendant(of: upcoming, matching: find.text(name)), findsOneWidget);
      expect(find.descendant(of: upcoming, matching: icon(GtIconName.lock)), findsOneWidget);
      expect(
        find.descendant(of: cell('Ô $name chưa hoàn thành'), matching: find.text(name)),
        findsAtLeast(1),
      );
    }
    // Ổ khóa chỉ có ở tuần chưa tới
    expect(icon(GtIconName.lock), findsNWidgets(3));
  });

  for (final design in GtDesign.values) {
    testWidgets('BR-09 (APP-22), BR-14 (APP-42): bìa theo bộ ${design.label}, nút Poster đủ tương '
        'phản', (tester) async {
      serve(_data(stampCount: 9));
      await open(tester, design: design);

      final label = find.text('Poster mùa của tôi');
      final cover = design.colors.surfaceInverse;
      expect(
        find.ancestor(
          of: label,
          matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == cover),
        ),
        findsOneWidget,
      );
      final text = tester.widget<Text>(label).style!.color!;
      final contrast = (text.computeLuminance() + 0.05) / (cover.computeLuminance() + 0.05);
      expect(contrast, greaterThan(4.5));
    });
  }

  testWidgets('AT-03 (APP-22): bấm con tem mở APP-23', (tester) async {
    serve(_data());
    final app = await open(tester);

    await tapAndAdvance(tester, find.bySemanticsLabel('Tem Dễ'));

    expect(app.path, '/missions/5/stamp');
  });

  testWidgets('AT-04 (APP-22): bấm ô trống tuần này mở APP-09 của nhiệm vụ', (tester) async {
    serve(_data());
    final app = await open(tester);

    await tapAndAdvance(tester, find.bySemanticsLabel('Ô Vừa còn trống'));

    expect(app.path, '/missions/8');
  });

  testWidgets(
    'AT-05 (APP-22): chọn mùa cũ thì tải đủ tuần của mùa, ô không làm ghi "Chưa hoàn thành"',
    (tester) async {
      serve(_data());
      when(() => api.getPassport(cityId: 1, seasonId: 1)).thenAnswer(
        (_) async => _data(
          seasonId: 1,
          weeks: [_week(2, PassportWeekStatus.past), _week(1, PassportWeekStatus.past, stamp: 5)],
        ),
      );
      await open(tester);

      await tapAndAdvance(tester, find.text('Mùa 2'));
      await tapAndAdvance(tester, find.text('Mùa 1').last);

      verify(() => api.getPassport(cityId: 1, seasonId: 1)).called(1);
      expect(find.text('Chưa hoàn thành'), findsNWidgets(5));
      expect(find.text(' (tuần này)'), findsNothing);
    },
  );

  testWidgets(
    'AT-06 (APP-22): thành phố chưa có tem thì trống, "Xem nhiệm vụ tuần này" mở APP-07',
    (tester) async {
      serve(_data(stampCount: 0));
      final app = await open(tester);
      expect(find.text('Hộ chiếu Hà Nội đang trống'), findsOneWidget);
      expect(find.text('Tạo nhóm'), findsNothing);

      await tapAndAdvance(tester, find.text('Xem nhiệm vụ tuần này'));

      expect(app.path, '/home');
    },
  );

  testWidgets(
    'AT-11 (APP-22): thành phố và mùa là ô thả xuống; chọn thành phố khác thì mở cuốn đó',
    (tester) async {
      serve(_data());
      await open(tester);
      expect(find.byType(GtDropdown), findsNWidgets(2));
      expect(find.text('Đà Nẵng'), findsNothing);

      // Chọn lại thành phố đang xem: không tải lại
      await tapAndAdvance(tester, find.text('Hà Nội'));
      await tapAndAdvance(tester, find.text('Hà Nội').last);
      verifyNever(() => api.getPassport(cityId: 1, seasonId: any(named: 'seasonId')));

      await tapAndAdvance(tester, find.text('Hà Nội'));
      await tapAndAdvance(tester, find.text('Đà Nẵng'));
      verify(() => api.getPassport(cityId: 2, seasonId: any(named: 'seasonId'))).called(1);
    },
  );

  testWidgets('AT-07 (APP-22): chưa có nhóm và chưa có tem thì thêm "Tạo nhóm", "Nhập mã nhóm"', (
    tester,
  ) async {
    serve(_data(stampCount: 0, hasGroup: false));

    await open(tester);

    expect(find.text('Tạo nhóm'), findsOneWidget);
    expect(find.text('Nhập mã nhóm'), findsOneWidget);
  });

  testWidgets('AT-08 (APP-22): đã rời nhóm vẫn còn tem và bấm mở được', (tester) async {
    serve(_data(hasGroup: false));
    final app = await open(tester);

    await tapAndAdvance(tester, find.bySemanticsLabel('Tem Dễ'));

    expect(app.path, '/missions/5/stamp');
  });

  testWidgets('AT-10 (APP-22): mất mạng thì banner MSG-47-01, lưới rỗng; "Thử lại" tải được', (
    tester,
  ) async {
    when(
      () => api.getPassport(
        cityId: any(named: 'cityId'),
        seasonId: any(named: 'seasonId'),
      ),
    ).thenThrow(offline());
    final app = await open(tester);
    expect(app.banner, ErrorBanner.network);
    expect(find.byType(StampMark), findsNothing);

    serve(_data());
    await app.container.read(systemOverlayControllerProvider).retryAction!();
    await advance(tester);

    expect(find.text('Tuần 1'), findsOneWidget);
  });

  testWidgets('AT-12 (APP-22): bìa nền đậm thì giờ, sóng, pin màu sáng', (tester) async {
    serve(_data());

    await open(tester);

    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('AT-14 (APP-22): tuần này trên cùng, rồi tuần đã qua, tuần chưa tới ở cuối', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2000);
    serve(
      _data(
        weeks: [
          _week(5, PassportWeekStatus.future),
          _week(4, PassportWeekStatus.future),
          _week(3, PassportWeekStatus.current, mission: 8),
          _week(2, PassportWeekStatus.past),
          _week(1, PassportWeekStatus.past, stamp: 5),
        ],
      ),
    );
    await open(tester);
    tester.view.physicalSize = const Size(400, 2000);
    await advance(tester);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final order = [
      for (final text in ['Tuần 3', 'Tuần 2', 'Tuần 1', 'Sắp tới', 'Tuần 4', 'Tuần 5']) top(text),
    ];
    expect(order, [...order]..sort());
  });

  testWidgets('AT-15 (APP-22): kéo xuống thì nội dung không đè lên giờ, sóng, pin', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    tester.view.viewPadding = const FakeViewPadding(top: 40);
    serve(_data());
    await open(tester);

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await advance(tester);

    final strip = find.byKey(const ValueKey('passport-status-strip'));
    expect(tester.getRect(strip), const Rect.fromLTWH(0, 0, 400, 40));
    expect(
      tester.widget<ColoredBox>(strip).color,
      GtTheme.light().extension<GtColors>()!.surfaceInverse,
    );
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  for (final width in [320.0, 400.0]) {
    testWidgets('AT-13 (APP-22): con dấu có tên thành phố, ngày; đủ chỗ ở máy rộng $width', (
      tester,
    ) async {
      serve(_data());
      await open(tester);
      tester.view.physicalSize = Size(width, 1000);
      await advance(tester);

      expect(tester.takeException(), isNull);
      final stamped = find.byWidgetPredicate(
        (w) => w is StampMark && w.kind == PassportCell.stamped,
        skipOffstage: false,
      );
      Finder inside(Finder f) => find.descendant(of: stamped, matching: f, skipOffstage: false);
      expect(inside(find.text('HÀ NỘI', skipOffstage: false)), findsOneWidget);
      expect(inside(find.text('14.12.2026', skipOffstage: false)), findsOneWidget);
      final size = tester.getSize(stamped);
      expect(size.width, size.height); // không bị bóp méo
      // Ô chưa có tem không có tên thành phố
      expect(find.text('HÀ NỘI', skipOffstage: false), findsOneWidget);
    });
  }

  for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (400.0, 1.0)]) {
    testWidgets('AT-19 (APP-22): dưới con tem có tên nhiệm vụ, tên dài không tràn; máy rộng '
        '$width, cỡ chữ $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const long = 'Đi hết phố đi bộ Hồ Gươm rồi ăn kem Tràng Tiền cùng cả nhóm';
      PassportSlot slot(PassportDifficulty d, int id, String title) => PassportSlot(
        difficulty: d,
        stamp: PassportStamp(missionId: id, awardedAt: DateTime(2026, 12, 14), missionTitle: title),
      );
      serve(
        _data(
          weeks: [
            PassportWeek(
              weekNo: 1,
              status: PassportWeekStatus.current,
              slots: [
                slot(PassportDifficulty.easy, 5, 'Bánh mì'),
                slot(PassportDifficulty.medium, 6, long),
                _slot(PassportDifficulty.hard, mission: 8),
              ],
            ),
          ],
        ),
      );
      final app = await open(tester);
      tester.view.physicalSize = Size(width, 1400);
      await advance(tester);

      expect(tester.takeException(), isNull);
      final marks = find.byType(StampMark);
      final name = tester.getRect(find.text('Bánh mì'));
      expect(name.top, greaterThanOrEqualTo(tester.getRect(marks.at(0)).bottom));
      expect(tester.getRect(find.text(long)).overlaps(name), isFalse);
      // Ba con dấu vẫn thẳng hàng dù tên dài ngắn khác nhau
      expect({for (var i = 0; i < 3; i++) tester.getTopLeft(marks.at(i)).dy}, hasLength(1));
      expect(find.bySemanticsLabel('Tem Vừa, nhiệm vụ $long'), findsOneWidget);

      await tapAndAdvance(tester, find.text('Bánh mì'));
      expect(app.path, '/missions/5/stamp');
    });
  }
}
