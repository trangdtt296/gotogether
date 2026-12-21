import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/app/shell/main_tab_shell.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/presentation/screens/app40_profile_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements ProfileApi;

MeOverview _me({int stamps = 5, int groups = 2, int badges = 3}) => MeOverview(
  joinedAt: DateTime.utc(2026, 10, 31, 17, 30),
  displayName: 'Minh Anh',
  cityName: 'Hà Nội',
  stampCount: stamps,
  groupCount: groups,
  badgeCount: badges,
);

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(api.getOverview).thenAnswer((_) async => _me());
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/profile',
    screens: {
      '/profile': const MainTabShell(current: MainTab.profile, child: App40ProfileScreen()),
    },
    overrides: [profileApiProvider.overrideWithValue(api)],
  );

  testWidgets('AT-01 (APP-40): ảnh, tên, thành phố, ngày tham gia, bút, bánh răng, 3 ô số', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Minh Anh'), findsWidgets);
    expect(find.text('Hà Nội, tham gia từ 11/2026'), findsOneWidget);
    expect(find.byType(GtAvatar), findsOneWidget);
    expect(find.byTooltip('Sửa hồ sơ'), findsOneWidget);
    expect(find.byTooltip('Cài đặt'), findsOneWidget);
    expect(find.text('Tem'), findsOneWidget);
    expect(find.text('Nhóm'), findsNWidgets(2)); // ô số + tab "Nhóm" ở thanh dưới
    expect(find.text('Huy hiệu'), findsOneWidget);
    expect(find.byType(GtIcon), findsWidgets);
  });

  testWidgets('AT-02 (APP-40): không hiện ngày sinh, giới tính', (tester) async {
    await open(tester);

    expect(find.textContaining('Ngày sinh'), findsNothing);
    expect(find.textContaining('Giới tính'), findsNothing);
    expect(find.textContaining('Nam'), findsNothing);
  });

  testWidgets('AT-03 (APP-40): MVP chỉ có Bộ sưu tập, Đề xuất nhiệm vụ', (tester) async {
    await open(tester);

    expect(find.text('Bộ sưu tập của tôi'), findsOneWidget);
    expect(find.text('Đề xuất nhiệm vụ'), findsOneWidget);
    for (final hidden in ['Ví voucher', 'Vé của tôi', 'Chung kết mùa', 'Premium']) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
  });

  testWidgets('AT-04 (APP-40): 5 tem, 2 nhóm, 3 huy hiệu thì 3 ô hiện 5, 2, 3', (tester) async {
    await open(tester);

    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('AT-05 (APP-40): tài khoản mới chưa có số liệu thì 3 ô hiện 0, mục vẫn bấm được', (
    tester,
  ) async {
    when(api.getOverview).thenAnswer((_) async => _me(stamps: 0, groups: 0, badges: 0));
    final app = await open(tester);

    expect(find.text('0'), findsNWidgets(3));
    await tapAndAdvance(tester, find.text('Bộ sưu tập của tôi'));
    expect(app.path, Routes.app26Collection);
  });

  testWidgets('AT-06 (APP-40): bấm biểu tượng bút thì mở APP-41', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byTooltip('Sửa hồ sơ'));

    expect(app.path, Routes.app41EditProfile);
  });

  testWidgets('AT-07 (APP-40): bấm "Bộ sưu tập", "Đề xuất nhiệm vụ" mở APP-26, APP-31', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Bộ sưu tập của tôi'));
    expect(app.path, Routes.app26Collection);
    app.router.pop();
    await advance(tester);
    await tapAndAdvance(tester, find.text('Đề xuất nhiệm vụ'));

    expect(app.path, Routes.app31Proposals);
  });

  testWidgets('AT-08 (APP-40): bấm bánh răng thì mở APP-42', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byTooltip('Cài đặt'));

    expect(app.path, Routes.app42Settings);
  });

  testWidgets('AT-09 (APP-40): mất mạng thì banner MSG-47-01, 3 ô gạch ngang, mục vẫn bấm được', (
    tester,
  ) async {
    when(api.getOverview).thenThrow(offline());
    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('–'), findsNWidgets(3));
    await tapAndAdvance(tester, find.text('Đề xuất nhiệm vụ'));
    expect(app.path, Routes.app31Proposals);
  });

  testWidgets('AT-10 (APP-40): máy chủ lỗi thì banner MSG-47-08, 3 ô gạch ngang', (tester) async {
    when(api.getOverview).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    expect(app.banner, ErrorBanner.server);
    expect(find.text('–'), findsNWidgets(3));
  });

  testWidgets('AT-11 (APP-40): thanh dưới có tab "Hồ sơ" đang chọn', (tester) async {
    await open(tester);

    final nav = tester.widget<GtBottomNav>(find.byType(GtBottomNav));
    expect(nav.items[nav.currentIndex].label, 'Hồ sơ');
  });
}
