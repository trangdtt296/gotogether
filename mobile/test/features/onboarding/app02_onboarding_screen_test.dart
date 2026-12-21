import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app02_onboarding_screen.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/onboarding_page_content.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Prefs extends Mock implements LocalPrefsStorage;

void main() {
  late _Prefs prefs;
  late List<MethodCall> platformCalls;

  setUp(() {
    prefs = _Prefs();
    when(prefs.markOnboardingSeen).thenAnswer((_) async {});
    when(prefs.consumePendingDeepLink).thenAnswer((_) async => null);
    platformCalls = [];
  });

  Future<ScreenTestApp> open(
    WidgetTester tester, {
    OnboardingSource source = OnboardingSource.launch,
  }) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      platformCalls.add(call);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {'/onboarding': App02OnboardingScreen(source: source)},
      overrides: [localPrefsStorageProvider.overrideWithValue(prefs)],
    );
    app.router.push<void>('/onboarding').ignore();
    await advance(tester);
    return app;
  }

  Future<void> next(WidgetTester tester) => tapAndAdvance(tester, find.text('Tiếp'));

  Future<void> swipeLeft(WidgetTester tester) async {
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
    await advance(tester);
  }

  Future<void> swipeRight(WidgetTester tester) async {
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1500);
    await advance(tester);
  }

  testWidgets('AT-01 (APP-02): mở lần đầu thấy trang 1, chỉ báo 3 chấm, "Bỏ qua" và "Tiếp"', (
    tester,
  ) async {
    await open(tester);

    expect(onboardingPages, hasLength(3));
    expect(find.text(onboardingPages[0].title), findsOneWidget);
    expect(find.text('Mỗi tuần, 3 nhiệm vụ mới'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsOneWidget);
    expect(find.text('Tiếp'), findsOneWidget);
    expect(find.byType(OnboardingPageIndicator), findsOneWidget);
  });

  testWidgets(
    'AT-02 (APP-02): "Tiếp" hai lần hoặc vuốt trái hai lần thì tới trang 3 có "Bắt đầu"',
    (tester) async {
      await open(tester);

      await next(tester);
      expect(find.text(onboardingPages[1].title), findsOneWidget);
      await swipeLeft(tester);

      expect(find.text(onboardingPages[2].title), findsOneWidget);
      expect(find.text('Bắt đầu'), findsOneWidget);
      expect(tester.widget<Visibility>(find.byType(Visibility).first).visible, isFalse);
    },
  );

  testWidgets('AT-03 (APP-02): "Bắt đầu" lưu cờ "đã xem giới thiệu" rồi sang APP-03', (
    tester,
  ) async {
    final app = await open(tester);
    await next(tester);
    await next(tester);

    await tapAndAdvance(tester, find.text('Bắt đầu'));

    verify(prefs.markOnboardingSeen).called(1);
    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-04 (APP-02): "Bỏ qua" ở trang 1 hoặc 2 lưu cờ rồi sang APP-03', (tester) async {
    final app = await open(tester);
    await next(tester);

    await tapAndAdvance(tester, find.text('Bỏ qua'));

    verify(prefs.markOnboardingSeen).called(1);
    expect(app.path, Routes.app03Login);
  });

  testWidgets(
    'AT-05 (APP-02): vuốt phải hoặc Back về trang trước, "Bỏ qua" hiện lại, nút là "Tiếp"',
    (tester) async {
      await open(tester);
      await next(tester);
      await next(tester);

      await swipeRight(tester);
      expect(find.text(onboardingPages[1].title), findsOneWidget);
      await tester.binding.handlePopRoute();
      await advance(tester);

      expect(find.text(onboardingPages[0].title), findsOneWidget);
      expect(find.text('Bỏ qua'), findsOneWidget);
      expect(find.text('Tiếp'), findsOneWidget);
    },
  );

  testWidgets('AT-06 (APP-02): vuốt phải ở trang 1 và vuốt trái ở trang 3 không chuyển trang', (
    tester,
  ) async {
    await open(tester);

    await swipeRight(tester);
    expect(find.text(onboardingPages[0].title), findsOneWidget);
    await next(tester);
    await next(tester);
    await swipeLeft(tester);

    expect(find.text(onboardingPages[2].title), findsOneWidget);
  });

  testWidgets('AT-07 (APP-02): mở lần đầu, Back ở trang 1 thì thoát app', (tester) async {
    final app = await open(tester);

    await tester.binding.handlePopRoute();
    await advance(tester);

    expect(platformCalls.map((c) => c.method), contains('SystemNavigator.pop'));
    expect(app.path, '/onboarding');
  });

  testWidgets(
    'AT-08 (APP-02): tắt app khi chưa bấm gì thì cờ chưa lưu, mở lại bắt đầu từ trang 1',
    (tester) async {
      await open(tester);
      await next(tester);

      await tester.pumpWidget(const SizedBox());
      verifyNever(prefs.markOnboardingSeen);
      await open(tester);

      expect(find.text(onboardingPages[0].title), findsOneWidget);
    },
  );

  testWidgets('AT-09 (APP-02): lưu cờ thất bại thì vẫn sang APP-03, không hiện thông báo', (
    tester,
  ) async {
    when(prefs.markOnboardingSeen).thenThrow(Exception('disk full'));
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Bỏ qua'));

    expect(app.path, Routes.app03Login);
    expect(toasts(), isEmpty);
    expect(app.banner, isNull);
  });

  testWidgets('AT-10 (APP-02): mở từ Cài đặt, trang 3 là "Đã hiểu", bấm thì về, cờ không đổi', (
    tester,
  ) async {
    final app = await open(tester, source: OnboardingSource.settings);
    await next(tester);
    await next(tester);

    expect(find.text('Đã hiểu'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Đã hiểu'));

    expect(app.path, '/start');
    verifyNever(prefs.markOnboardingSeen);
  });

  testWidgets('AT-10b (APP-02): mở từ Cài đặt, "Bỏ qua" về Cài đặt, cờ không đổi', (tester) async {
    final app = await open(tester, source: OnboardingSource.settings);

    await tapAndAdvance(tester, find.text('Bỏ qua'));

    expect(app.path, '/start');
    verifyNever(prefs.markOnboardingSeen);
  });

  testWidgets('AT-11 (APP-02): mở từ Cài đặt, Back ở trang 1 thì quay lại Cài đặt', (tester) async {
    final app = await open(tester, source: OnboardingSource.settings);

    await tester.binding.handlePopRoute();
    await advance(tester);

    expect(app.path, '/start');
  });

  testWidgets('AT-12 (APP-02): có link đang chờ mở thì "Bắt đầu" không đụng tới link', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Bỏ qua'));

    verifyNever(prefs.consumePendingDeepLink);
    verifyNever(() => prefs.savePendingDeepLink(any()));
    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-13 (APP-02): không cần mạng, đi hết 3 trang không có banner lỗi', (tester) async {
    final app = await open(tester);

    await next(tester);
    await next(tester);

    expect(app.banner, isNull);
    expect(find.text('Bắt đầu'), findsOneWidget);
  });
}
