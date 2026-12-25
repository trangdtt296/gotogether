import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/settings/data/push_registrar.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:gotogether/features/settings/presentation/screens/app42_settings_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Api extends Mock implements SettingsApi;

class _Push extends Mock implements PushRegistrar;

class _Session extends Mock implements SessionRepository;

class _Social implements SocialSignIn {
  _Social(this.result);

  String? result;

  @override
  Future<String?> signIn(SocialProvider provider) async => result;
}

class _FakeSettings extends Fake implements NotificationSettings;

class _FakeLink extends Fake implements LinkGoogleRequest;

class _FakeDelete extends Fake implements DeleteAccountRequest;

class _FakeDevice extends Fake implements DeviceOnlyRequest;

const _env = AppEnv(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
);

const _device = LoginDevice(
  deviceId: 'd1',
  deviceName: 'Android',
  platform: ClientPlatform.android,
);

const _withPassword = AccountSummary(
  hasPassword: true,
  username: 'minhanh_hn',
  email: 'minhanh@example.com',
);
const _googleOnly = AccountSummary(
  hasPassword: false,
  email: 'minhanh@example.com',
  googleLinked: true,
  googleEmail: 'minhanh@example.com',
  identityCount: 1,
);
const _withGoogle = AccountSummary(
  hasPassword: true,
  username: 'minhanh_hn',
  email: 'minhanh@example.com',
  googleLinked: true,
  googleEmail: 'minhanh@example.com',
  identityCount: 1,
);

void main() {
  late _Api api;
  late _Push push;
  late _Session session;
  late _Social social;
  late FakeUrlLauncher links;
  var settings = const NotificationSettings();

  setUpAll(() {
    registerFallbackValue(_FakeSettings());
    registerFallbackValue(_FakeLink());
    registerFallbackValue(_FakeDelete());
    registerFallbackValue(_FakeDevice());
  });

  setUp(() {
    api = _Api();
    push = _Push();
    session = _Session();
    social = _Social('google-token');
    links = FakeUrlLauncher();
    UrlLauncherPlatform.instance = links;
    settings = const NotificationSettings();
    when(() => api.account()).thenAnswer((_) async => _withPassword);
    when(() => api.notificationSettings()).thenAnswer((_) async => settings);
    when(() => api.updateNotificationSettings(any())).thenAnswer((i) async {
      return settings = i.positionalArguments.first as NotificationSettings;
    });
    when(() => api.leadershipHandovers()).thenAnswer((_) async => const []);
    when(() => api.logout()).thenAnswer((_) async {});
    when(() => push.sync()).thenAnswer((_) async {});
    when(() => push.unregister()).thenAnswer((_) async {});
    when(() => session.clear()).thenAnswer((_) async {});
  });

  Future<ScreenTestApp> open(WidgetTester tester) async {
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {Routes.app42Settings: const App42SettingsScreen(), '/start': const SizedBox()},
      overrides: [
        settingsApiProvider.overrideWithValue(api),
        pushRegistrarProvider.overrideWithValue(push),
        sessionRepositoryProvider.overrideWithValue(session),
        socialSignInProvider.overrideWithValue(social),
        loginDeviceProvider.overrideWith((_) async => _device),
        appVersionProvider.overrideWithValue('1.2.3'),
        appEnvProvider.overrideWithValue(_env),
      ],
      routes: [GoRoute(path: Routes.app02Onboarding, builder: (_, s) => Text(s.uri.toString()))],
    );
    app.router.push<void>(Routes.app42Settings).ignore();
    await advance(tester);
    return app;
  }

  Finder toggle(String label) =>
      find.descendant(of: find.widgetWithText(GtListTile, label), matching: find.byType(GtSwitch));

  bool on(WidgetTester tester, String label) => tester.widget<GtSwitch>(toggle(label)).value;

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
    await advance(tester);
  }

  testWidgets('AT-01 (APP-42): tài khoản có mật khẩu thấy đủ thông tin, công tắc đều bật', (
    tester,
  ) async {
    await open(tester);

    expect(on(tester, 'Nhiệm vụ mới và nhắc hạn'), isTrue);
    expect(on(tester, 'Hoạt động của nhóm'), isTrue);
    expect(on(tester, 'Đề xuất, huy hiệu, voucher'), isTrue);
    expect(find.text('Sự kiện và vé'), findsNothing);
    expect(find.byType(GtSwitch), findsNWidgets(3));
    expect(
      find.text('Thông báo về Premium, lượt hoàn thành bị hủy và tài khoản luôn được gửi.'),
      findsOneWidget,
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Tên đăng nhập'), findsOneWidget);
    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    await scrollTo(tester, find.text('Xóa tài khoản'));
    expect(find.text('Đăng xuất'), findsOneWidget);
    expect(find.text('Xóa tài khoản'), findsOneWidget);
  });

  testWidgets('AT-01, AT-14 (APP-42): nhóm Hỗ trợ có dòng mở APP-43', (tester) async {
    final app = await open(tester);

    await scrollTo(tester, find.text('Báo cáo sự cố và Hỗ trợ'));
    expect(find.text('Hỗ trợ'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Báo cáo sự cố và Hỗ trợ'));

    expect(app.path, Routes.app43Support);
  });

  testWidgets(
    'AT-02 (APP-42): chỉ đăng nhập bằng Google thì không có Tên đăng nhập, Đổi mật khẩu, Hủy liên kết',
    (tester) async {
      when(() => api.account()).thenAnswer((_) async => _googleOnly);
      await open(tester);

      expect(find.text('Tên đăng nhập'), findsNothing);
      expect(find.text('Đổi mật khẩu'), findsNothing);
      expect(find.text('Đã liên kết'), findsOneWidget);
      expect(find.text('Hủy liên kết'), findsNothing);
    },
  );

  testWidgets('AT-03 (APP-42): chưa liên kết Google thì ghi "Chưa liên kết" kèm nút "Liên kết"', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Chưa liên kết'), findsOneWidget);
    expect(find.widgetWithText(GtButton, 'Liên kết'), findsOneWidget);
  });

  testWidgets('AT-04 (APP-42): gạt công tắc thì lưu ngay, mở lại vẫn giữ trạng thái', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, toggle('Hoạt động của nhóm'));

    expect(on(tester, 'Hoạt động của nhóm'), isFalse);
    expect(settings.groupActivity, isFalse);
    expect(settings.newMission, isTrue);
    app.router.pop();
    await advance(tester);
    app.router.push<void>(Routes.app42Settings).ignore();
    await advance(tester);
    expect(on(tester, 'Hoạt động của nhóm'), isFalse);
  });

  testWidgets(
    'AT-05 (APP-42): mất mạng thì công tắc trả về như cũ, hiện banner, không lưu lại để gửi sau',
    (tester) async {
      when(() => api.updateNotificationSettings(any())).thenThrow(offline());
      final app = await open(tester);

      await tapAndAdvance(tester, toggle('Nhiệm vụ mới và nhắc hạn'));

      expect(on(tester, 'Nhiệm vụ mới và nhắc hạn'), isTrue);
      expect(app.banner, ErrorBanner.network);
      verify(() => api.updateNotificationSettings(any())).called(1);
      await advance(tester);
      verifyNever(() => api.updateNotificationSettings(any()));
    },
  );

  testWidgets('AT-05 (APP-42): máy chủ lỗi thì công tắc trả về như cũ, hiện banner MSG-47-08', (
    tester,
  ) async {
    when(() => api.updateNotificationSettings(any())).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    await tapAndAdvance(tester, toggle('Hoạt động của nhóm'));

    expect(on(tester, 'Hoạt động của nhóm'), isTrue);
    expect(app.banner, ErrorBanner.server);
  });

  testWidgets('AT-06 (APP-42): liên kết Google thành công thì toast MSG-42-01', (tester) async {
    when(() => api.linkGoogle(any())).thenAnswer((_) async {});
    await open(tester);

    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Liên kết'));

    verify(() => api.linkGoogle(any())).called(1);
    expect(toasts(), contains(msgBody(MsgCode.MSG_42_01)));
  });

  testWidgets('AT-07 (APP-42): máy chủ từ chối thì popup MSG-42-02 có nút "Đã hiểu"', (
    tester,
  ) async {
    when(() => api.linkGoogle(any())).thenThrow(problem(409, 'MSG-42-02'));
    await open(tester);

    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Liên kết'));

    expect(find.text(msgInfo(MsgCode.MSG_42_02).title), findsOneWidget);
    expect(find.text(msgBody(MsgCode.MSG_42_02)), findsOneWidget);
    expect(find.text('Đã hiểu'), findsOneWidget);
  });

  testWidgets(
    'AT-08 (APP-42): hủy liên kết có xác nhận MSG-42-06, xong dòng Google về "Chưa liên kết"',
    (tester) async {
      var linked = true;
      when(() => api.account()).thenAnswer((_) async => linked ? _withGoogle : _withPassword);
      when(() => api.unlinkGoogle()).thenAnswer((_) async => linked = false);
      await open(tester);

      await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Hủy liên kết'));
      expect(find.text(msgInfo(MsgCode.MSG_42_06).title), findsOneWidget);
      await tapAndAdvance(tester, find.text('Hủy liên kết').last);

      verify(() => api.unlinkGoogle()).called(1);
      expect(find.text('Chưa liên kết'), findsOneWidget);
      expect(find.text('Đổi mật khẩu'), findsOneWidget);
    },
  );

  testWidgets('AT-10 (APP-42): "Đổi mật khẩu" mở APP-51', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Đổi mật khẩu'));

    expect(app.path, Routes.app51ChangePassword);
  });

  testWidgets('AT-10 (APP-42): đổi xong về APP-42 với toast MSG-51-06', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Đổi mật khẩu'));
    app.router.pop(true);
    await advance(tester);

    expect(app.path, Routes.app42Settings);
    expect(toasts(), contains(msgBody(MsgCode.MSG_51_06)));
  });

  testWidgets('AT-11 (APP-42): "Hướng dẫn cách chơi" mở APP-02 ở chế độ xem lại', (tester) async {
    await open(tester);

    await scrollTo(tester, find.text('Hướng dẫn cách chơi'));
    await tapAndAdvance(tester, find.text('Hướng dẫn cách chơi'));

    expect(find.text('/onboarding?source=settings'), findsOneWidget);
  });

  testWidgets(
    'AT-12 (APP-42): "Điều khoản và quyền riêng tư" mở trang web trong trình duyệt trong app',
    (tester) async {
      await open(tester);

      await scrollTo(tester, find.text('Điều khoản và quyền riêng tư'));
      await tapAndAdvance(tester, find.text('Điều khoản và quyền riêng tư'));

      expect(links.opened, hasLength(1));
      expect(links.opened.single, startsWith('http'));
    },
  );

  testWidgets('AT-13 (APP-42): dòng cuối nhóm Khác ghi số phiên bản, chỉ để xem', (tester) async {
    await open(tester);

    await scrollTo(tester, find.text('Phiên bản'));

    expect(find.text('Phiên bản'), findsOneWidget);
    expect(find.text('1.2.3'), findsOneWidget);
  });

  testWidgets('AT-15 (APP-42): MVP không có Gói Premium của tôi, Khôi phục giao dịch, nút Apple', (
    tester,
  ) async {
    await open(tester);

    expect(find.textContaining('Premium của tôi'), findsNothing);
    expect(find.text('Khôi phục giao dịch'), findsNothing);
    expect(find.text('Apple'), findsNothing);
  });

  testWidgets('AT-16 (APP-42): "Không" ở lại, "Có" xóa phiên và về APP-03', (tester) async {
    final app = await open(tester);
    await scrollTo(tester, find.text('Đăng xuất'));

    await tapAndAdvance(tester, find.text('Đăng xuất'));
    expect(find.text(msgInfo(MsgCode.MSG_42_03).title), findsOneWidget);
    await tapAndAdvance(tester, find.text('Không'));
    expect(app.path, Routes.app42Settings);
    verifyNever(() => session.clear());

    await tapAndAdvance(tester, find.text('Đăng xuất'));
    await tapAndAdvance(tester, find.text('Có'));

    verify(() => session.clear()).called(1);
    expect(app.path, Routes.app03Login);
  });

  testWidgets('AT-17 (APP-42): thành viên thường thấy MSG-42-04 chỉ có đoạn chung', (tester) async {
    await open(tester);
    await scrollTo(tester, find.text('Xóa tài khoản'));

    await tapAndAdvance(tester, find.text('Xóa tài khoản'));

    expect(find.text(msgInfo(MsgCode.MSG_42_04).title), findsOneWidget);
    expect(find.textContaining('Đăng nhập lại trong 30 ngày để hủy xóa.'), findsOneWidget);
    expect(find.textContaining('không tự hủy gói'), findsNothing);
    expect(find.textContaining('chưa dùng'), findsNothing);
    expect(find.textContaining('trưởng nhóm'), findsNothing);
  });

  testWidgets('AT-18 (APP-42): trưởng nhóm thấy ai nhận quyền, nhóm nào sẽ giải tán', (
    tester,
  ) async {
    when(() => api.leadershipHandovers()).thenAnswer(
      (_) async => const [
        LeadershipHandover(groupName: 'Đi Đâu Đó', successorName: 'An'),
        LeadershipHandover(groupName: 'Một Mình'),
      ],
    );
    await open(tester);
    await scrollTo(tester, find.text('Xóa tài khoản'));

    await tapAndAdvance(tester, find.text('Xóa tài khoản'));

    expect(find.textContaining('Quyền trưởng nhóm Đi Đâu Đó sẽ tự chuyển cho An.'), findsOneWidget);
    expect(find.textContaining('Nhóm Một Mình chỉ còn bạn nên sẽ giải tán'), findsOneWidget);
  });

  testWidgets('BR-07 (APP-42): chưa biết ai nhận quyền (mất mạng) thì chưa cho xóa', (
    tester,
  ) async {
    when(() => api.leadershipHandovers()).thenThrow(
      DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError),
    );
    await open(tester);
    await scrollTo(tester, find.text('Xóa tài khoản'));

    await tapAndAdvance(tester, find.text('Xóa tài khoản'));

    expect(find.text(msgInfo(MsgCode.MSG_42_04).title), findsNothing);
  });

  Future<ScreenTestApp> openDelete(WidgetTester tester) async {
    final app = await open(tester);
    await scrollTo(tester, find.text('Xóa tài khoản'));
    await tapAndAdvance(tester, find.text('Xóa tài khoản'));
    await tapAndAdvance(tester, find.text('Tiếp tục'));
    return app;
  }

  testWidgets(
    'AT-19 (APP-42): đúng mật khẩu thì gửi yêu cầu xóa, xóa phiên trên máy, về APP-03 kèm toast',
    (tester) async {
      when(() => api.deleteAccount(any())).thenAnswer((_) async {});
      final app = await openDelete(tester);

      await tester.enterText(find.byType(EditableText), 'Secret@123');
      await advance(tester);
      await tapAndAdvance(tester, find.text('Xác nhận xóa'));

      final sent =
          verify(() => api.deleteAccount(captureAny())).captured.single as DeleteAccountRequest;
      expect(sent.password, 'Secret@123');
      verify(() => session.clear()).called(1);
      expect(app.path, Routes.app03Login);
      final extra = app.router.routerDelegate.currentConfiguration.extra;
      expect(extra, isA<App03LoginArgs>().having((a) => a.accountDeletionRequested, 'xóa', isTrue));
    },
  );

  testWidgets(
    'AT-20 (APP-42): chưa có mật khẩu thì bảng bảo "Gửi mã", gửi xong có 6 ô mã và đếm ngược',
    (tester) async {
      when(() => api.account()).thenAnswer((_) async => _googleOnly);
      final now = DateTime.now().toUtc();
      when(() => api.sendDeletionOtp(any())).thenAnswer(
        (_) async => DeletionOtpSent(
          codeSentAt: now,
          codeExpiresAt: now.add(const Duration(minutes: 10)),
          resendAvailableAt: now.add(const Duration(seconds: 60)),
        ),
      );
      when(() => api.deleteAccount(any())).thenAnswer((_) async {});
      final app = await openDelete(tester);

      expect(
        find.text('Bấm “Gửi mã” để nhận mã 6 số qua email minhanh@example.com.'),
        findsOneWidget,
      );
      await tapAndAdvance(tester, find.text('Gửi mã'));
      expect(find.byType(GtOtpField), findsOneWidget);
      expect(find.textContaining('Gửi lại mã sau'), findsOneWidget);

      await tester.enterText(
        find.descendant(of: find.byType(GtOtpField), matching: find.byType(EditableText)),
        '123456',
      );
      await advance(tester);

      final sent =
          verify(() => api.deleteAccount(captureAny())).captured.last as DeleteAccountRequest;
      expect(sent.code, '123456');
      expect(app.path, Routes.app03Login);
    },
  );

  testWidgets(
    'AT-21 (APP-42): sai mật khẩu thì dòng lỗi MSG-42-12 còn n lần thử; ô trống không gửi',
    (tester) async {
      when(() => api.deleteAccount(any())).thenThrow(problem(400, 'MSG-42-12', {'n': 2}));
      await openDelete(tester);

      final confirm = find.widgetWithText(GtButton, 'Xác nhận xóa');
      expect(tester.widget<GtButton>(confirm).onPressed, isNull);
      verifyNever(() => api.deleteAccount(any()));

      await tester.enterText(find.byType(EditableText), 'Sai@12345');
      await advance(tester);
      await tapAndAdvance(tester, confirm);

      expect(find.text(msgBody(MsgCode.MSG_42_12, {'n': 2})), findsOneWidget);
    },
  );

  testWidgets('AT-22 (APP-42): sai mật khẩu quá số lần thì popup MSG-51-04', (tester) async {
    when(() => api.deleteAccount(any()))
        .thenThrow(problem(429, 'MSG-51-04', {'số lần tối đa': 5, 'số phút': 15}));
    await openDelete(tester);

    await tester.enterText(find.byType(EditableText), 'Sai@12345');
    await advance(tester);
    await tapAndAdvance(tester, find.text('Xác nhận xóa'));

    expect(find.text(msgInfo(MsgCode.MSG_51_04).title), findsOneWidget);
  });

  testWidgets('AT-22 (APP-42): gửi mã lỗi dịch vụ email thì popup MSG-04-09', (tester) async {
    when(() => api.account()).thenAnswer((_) async => _googleOnly);
    when(() => api.sendDeletionOtp(any())).thenThrow(problem(503, 'MSG-04-09'));
    await openDelete(tester);

    await tapAndAdvance(tester, find.text('Gửi mã'));

    expect(find.text(msgInfo(MsgCode.MSG_04_09).title), findsOneWidget);
  });

  testWidgets('AT-22 (APP-42): gửi mã quá giới hạn thì dòng lỗi MSG-04-05', (tester) async {
    when(() => api.account()).thenAnswer((_) async => _googleOnly);
    when(() => api.sendDeletionOtp(any())).thenThrow(problem(429, 'MSG-04-05', {'số phút': 10}));
    await openDelete(tester);

    await tapAndAdvance(tester, find.text('Gửi mã'));

    expect(find.textContaining('Bạn đã yêu cầu mã quá nhiều lần'), findsOneWidget);
  });

  testWidgets(
    'AT-25 (APP-42): mất mạng thì Liên kết, Hủy liên kết, Xóa tài khoản hiện MSG-47-01 và không thực hiện',
    (tester) async {
      when(() => api.linkGoogle(any())).thenThrow(offline());
      final app = await open(tester);

      await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Liên kết'));
      expect(app.banner, ErrorBanner.network);
      expect(find.text('Chưa liên kết'), findsOneWidget);
    },
  );

  testWidgets('AT-25 (APP-42): mất mạng khi hủy liên kết thì giữ nguyên liên kết', (tester) async {
    when(() => api.account()).thenAnswer((_) async => _withGoogle);
    when(() => api.unlinkGoogle()).thenThrow(offline());
    final app = await open(tester);

    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Hủy liên kết'));
    await tapAndAdvance(tester, find.text('Hủy liên kết').last);

    expect(app.banner, ErrorBanner.network);
    expect(find.widgetWithText(GtButton, 'Hủy liên kết'), findsOneWidget);
  });

  testWidgets('AT-25 (APP-42): mất mạng khi xóa tài khoản thì banner và không xóa phiên', (
    tester,
  ) async {
    when(() => api.deleteAccount(any())).thenThrow(offline());
    final app = await openDelete(tester);

    await tester.enterText(find.byType(EditableText), 'Secret@123');
    await advance(tester);
    await tapAndAdvance(tester, find.text('Xác nhận xóa'));

    expect(app.banner, ErrorBanner.network);
    verifyNever(() => session.clear());
    expect(app.path, Routes.app42Settings);
  });

  testWidgets('AT-26 (APP-42): bấm "Giao diện" có đủ các bộ, bấm một bộ thì đổi và lưu ngay', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final semantics = tester.ensureSemantics();
    final app = await open(tester);
    await scrollTo(tester, find.text('Giao diện'));
    expect(find.text('Cam nắng'), findsOneWidget);

    await tapAndAdvance(tester, find.text('Giao diện'));
    for (final d in GtDesign.values) {
      expect(
        tester.getSemantics(find.bySemanticsLabel('${d.label}. ${d.description}')),
        isSemantics(isChecked: d == GtDesign.sunset, isInMutuallyExclusiveGroup: true),
      );
    }
    await tapAndAdvance(tester, find.text('Soda chanh'));

    expect(app.container.read(appDesignProvider), GtDesign.soda);
    expect(await const FlutterSecureStorage().read(key: 'design'), 'soda');
    // Bảng vẫn mở để thử bộ khác; dòng "Giao diện" phía sau ghi tên bộ mới
    expect(find.text('Matcha dâu'), findsOneWidget);
    expect(find.text('Soda chanh'), findsNWidgets(2));
    semantics.dispose();
  });
}
