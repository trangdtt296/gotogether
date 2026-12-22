import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart';
import 'package:gotogether/features/onboarding/presentation/screens/app05_profile_setup_screen.dart';
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/platform_fakes.dart';
import '../../support/screen_test_app.dart';

class _Api extends Mock implements ProfileApi;

class _Prefs extends Mock implements LocalPrefsStorage;

class _Picker extends AvatarPicker {
  _Picker(this.result);

  final AvatarPickResult result;

  @override
  Future<AvatarPickResult> pick(AvatarSource source) async => result;
}

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _FakeComplete extends Fake implements CompleteProfileRequest;

class _FakeFile extends Fake implements MultipartFile;

const _cities = [
  City(id: 1, code: 'HN', name: 'Hà Nội', shortName: 'Hà Nội'),
  City(id: 2, code: 'HCM', name: 'TP.HCM', shortName: 'HCM'),
  City(id: 3, code: 'DN', name: 'Đà Nẵng', shortName: 'Đà Nẵng'),
];

void main() {
  late _Api api;
  late _Prefs prefs;
  late FakePermissions permissions;
  late List<MethodCall> platformCalls;

  setUpAll(() {
    registerFallbackValue(_FakeComplete());
    registerFallbackValue(_FakeFile());
  });

  setUp(() {
    api = _Api();
    prefs = _Prefs();
    permissions = FakePermissions(AppPermissionState.notAsked);
    platformCalls = [];
    when(api.getProfile).thenAnswer((_) async => const Profile());
    when(api.listCities).thenAnswer((_) async => _cities);
    when(() => api.completeProfile(any())).thenAnswer((_) async => const Profile());
    when(prefs.markOnboardingDone).thenAnswer((_) async {});
    when(prefs.consumePendingDeepLink).thenAnswer((_) async => null);
  });

  Future<ScreenTestApp> open(WidgetTester tester, {AvatarPickResult? pick}) async {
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
    return await openScreenApp(
      tester,
      location: '/profile-setup',
      screens: {'/profile-setup': const App05ProfileSetupScreen()},
      overrides: [
        profileApiProvider.overrideWithValue(api),
        localPrefsStorageProvider.overrideWithValue(prefs),
        appPermissionsProvider.overrideWithValue(permissions),
        if (pick != null) avatarPickerProvider.overrideWithValue(_Picker(pick)),
      ],
    );
  }

  Finder next() => find.widgetWithText(GtButton, 'Tiếp tục');

  Future<void> typeName(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText).first, text);
    await advance(tester);
  }

  Future<void> pickBirth(WidgetTester tester, {int yearsBack = 0}) async {
    await tapAndAdvance(tester, find.text('Ngày / tháng / năm'));
    if (yearsBack != 0) {
      final today = DateTime.now();
      await tester.drag(find.text('${today.year - 18}'), Offset(0, -44.0 * yearsBack));
      await advance(tester);
    }
    await tapAndAdvance(tester, find.text('Xong'));
  }

  Future<void> fillValid(WidgetTester tester) async {
    await typeName(tester, 'Minh Anh');
    await pickBirth(tester);
    await tapAndAdvance(tester, find.text('Nữ'));
    await tapAndAdvance(tester, find.text('Hà Nội'));
  }

  testWidgets('AT-01 (APP-05): đăng nhập tên đăng nhập / email thì các ô đều trống, chưa chọn', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Bước 1 trên 2'), findsOneWidget);
    expect(find.text('Tạo hồ sơ của bạn'), findsOneWidget);
    expect(find.text('Bạn bè sẽ thấy tên và ảnh này trong nhóm.'), findsOneWidget);
    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, '');
    expect(find.text('Ngày / tháng / năm'), findsOneWidget);
    expect(find.text('Ví dụ: Minh Anh'), findsOneWidget);
    for (final city in ['Hà Nội', 'TP.HCM', 'Đà Nẵng']) {
      expect(find.text(city), findsOneWidget);
    }
    expect(tester.widget<GtChoiceGroup<Gender>>(find.byType(GtChoiceGroup<Gender>)).value, isNull);
  });

  testWidgets('AT-02 (APP-05): đăng nhập Google thì điền sẵn tên (cắt còn 30 ký tự) và ảnh', (
    tester,
  ) async {
    when(api.getProfile).thenAnswer(
      (_) async => Profile(
        displayName: 'A' * 40,
        hasAvatar: true,
        avatarUrl: 'http://test/a.jpg',
        signupMethod: SignupMethod.google,
      ),
    );
    await open(tester);

    final field = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(field.controller.text, 'A' * 30);
    await typeName(tester, 'Tên mới');
    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, 'Tên mới');
    expect(find.text('Đổi ảnh'), findsWidgets);
  });

  testWidgets(
    'AT-03 (APP-05): chưa nhập gì, bấm "Tiếp tục" thì hiện cả bốn lỗi, không gửi máy chủ',
    (tester) async {
      await open(tester);

      await tapAndAdvance(tester, next());

      expect(find.text(msgBody(MsgCode.MSG_05_01)), findsOneWidget);
      expect(find.text(msgBody(MsgCode.MSG_05_05)), findsOneWidget);
      expect(find.text(msgBody(MsgCode.MSG_05_12)), findsOneWidget);
      expect(find.text(msgBody(MsgCode.MSG_05_07)), findsOneWidget);
      verifyNever(() => api.completeProfile(any()));
    },
  );

  testWidgets('AT-04 (APP-05): sửa ô nào thì lỗi của ô đó tự ẩn', (tester) async {
    await open(tester);
    await tapAndAdvance(tester, next());

    await typeName(tester, 'Minh Anh');
    expect(find.text(msgBody(MsgCode.MSG_05_01)), findsNothing);
    await tapAndAdvance(tester, find.text('Nữ'));
    expect(find.text(msgBody(MsgCode.MSG_05_12)), findsNothing);
    await tapAndAdvance(tester, find.text('Hà Nội'));
    expect(find.text(msgBody(MsgCode.MSG_05_07)), findsNothing);
    await pickBirth(tester);

    expect(find.text(msgBody(MsgCode.MSG_05_05)), findsNothing);
  });

  testWidgets('AT-05 (APP-05): tên 1 ký tự, tên có ký tự lạ báo lỗi; không gõ quá 30 ký tự', (
    tester,
  ) async {
    await open(tester);

    await typeName(tester, 'A');
    await tapAndAdvance(tester, next());
    expect(find.text(msgBody(MsgCode.MSG_05_02)), findsOneWidget);
    await typeName(tester, 'Minh@Anh');
    await tapAndAdvance(tester, next());
    expect(find.text(msgBody(MsgCode.MSG_05_03)), findsOneWidget);
    await typeName(tester, 'B' * 35);

    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text.length, 30);
    expect(find.text('30/30'), findsOneWidget);
  });

  testWidgets('AT-06 (APP-05): bỏ khoảng trắng đầu cuối, gộp khoảng trắng liền nhau khi lưu', (
    tester,
  ) async {
    await open(tester);
    await fillValid(tester);
    await typeName(tester, '  Minh    Anh  ');

    await tapAndAdvance(tester, next());

    final sent =
        verify(() => api.completeProfile(captureAny())).captured.single as CompleteProfileRequest;
    expect(sent.displayName, 'Minh Anh');
  });

  testWidgets(
    'AT-07 (APP-05): bảng chọn ngày mặc định 01/01 năm hiện tại trừ 18, không chọn được tương lai',
    (tester) async {
      await open(tester);
      final today = DateTime.now();

      await tapAndAdvance(tester, find.text('Ngày / tháng / năm'));

      expect(find.text('Chọn ngày sinh'), findsOneWidget);
      expect(find.text('${today.year - 18}'), findsWidgets);
      expect(find.text('${today.year + 1}'), findsNothing);
      await tapAndAdvance(tester, find.text('Xong'));
      expect(find.text('01/01/${today.year - 18}'), findsOneWidget);
    },
  );

  testWidgets('AT-08 (APP-05): "Xong" điền ngày và ẩn lỗi, "Hủy" giữ giá trị cũ', (tester) async {
    await open(tester);
    final today = DateTime.now();
    await tapAndAdvance(tester, next());
    expect(find.text(msgBody(MsgCode.MSG_05_05)), findsOneWidget);

    await tapAndAdvance(tester, find.text('Ngày / tháng / năm'));
    await tapAndAdvance(tester, find.text('Hủy'));
    expect(find.text('Ngày / tháng / năm'), findsOneWidget);
    await pickBirth(tester);
    expect(find.text(msgBody(MsgCode.MSG_05_05)), findsNothing);
    await tapAndAdvance(tester, find.text('01/01/${today.year - 18}'));
    await tapAndAdvance(tester, find.text('Hủy'));

    expect(find.text('01/01/${today.year - 18}'), findsOneWidget);
  });

  testWidgets(
    'AT-09 (APP-05): chưa đủ 16 tuổi thì popup MSG-05-13 chỉ có "Sửa ngày sinh", không gửi',
    (tester) async {
      await open(tester);
      await fillValid(tester);
      await tapAndAdvance(tester, find.text('01/01/${DateTime.now().year - 18}'));
      await tester.drag(find.text('${DateTime.now().year - 18}'), const Offset(0, -44.0 * 3));
      await advance(tester);
      await tapAndAdvance(tester, find.text('Xong'));

      await tapAndAdvance(tester, next());

      expect(find.text('Ứng dụng dành cho người từ 16 tuổi'), findsWidgets);
      expect(find.text('Sửa ngày sinh'), findsOneWidget);
      expect(find.text('Đúng, ngày sinh này'), findsNothing);
      verifyNever(() => api.completeProfile(any()));
      await tapAndAdvance(tester, find.text('Sửa ngày sinh'));
      expect(find.text('Ứng dụng dành cho người từ 16 tuổi'), findsOneWidget); // lỗi dưới ô
    },
  );

  testWidgets('AT-10 (APP-05): vừa đủ 16 tuổi hôm nay thì không bị chặn', (tester) async {
    final app = await open(tester);
    await fillValid(tester);
    final now = DateTime.now();
    app.container
        .read(app05ProfileSetupControllerProvider.notifier)
        .setBirthDate(DateTime(now.year - 16, now.month, now.day));
    await advance(tester);

    await tapAndAdvance(tester, next());

    verify(() => api.completeProfile(any())).called(1);
    expect(app.path, Routes.app06Permissions);
  });

  testWidgets('AT-11 (APP-05): máy chủ phát hiện chưa đủ 16 tuổi thì popup MSG-05-13, không lưu', (
    tester,
  ) async {
    when(() => api.completeProfile(any())).thenThrow(problem(422, 'MSG-05-13'));
    final app = await open(tester);
    await fillValid(tester);

    await tapAndAdvance(tester, next());

    expect(find.text('Sửa ngày sinh'), findsOneWidget);
    expect(app.path, '/profile-setup');
  });

  testWidgets('AT-12 (APP-05): chọn giới tính, thành phố thì chỉ một nút được chọn mỗi nhóm', (
    tester,
  ) async {
    await open(tester);

    await tapAndAdvance(tester, find.text('Nam'));
    await tapAndAdvance(tester, find.text('Không nói'));
    await tapAndAdvance(tester, find.text('Hà Nội'));
    await tapAndAdvance(tester, find.text('Đà Nẵng'));

    expect(
      tester.widget<GtChoiceGroup<Gender>>(find.byType(GtChoiceGroup<Gender>)).value,
      Gender.undisclosed,
    );
    expect(tester.widget<GtChoiceGroup<int>>(find.byType(GtChoiceGroup<int>)).value, 3);
    for (final g in ['Nam', 'Nữ', 'Khác', 'Không nói']) {
      expect(find.text(g), findsOneWidget);
    }
  });

  testWidgets('AT-13 (APP-05): chưa có ảnh thì bảng chọn ảnh không có "Xóa ảnh"', (tester) async {
    await open(tester);

    await tapAndAdvance(tester, find.text('Thêm ảnh (không bắt buộc)'));

    expect(find.text('Chụp ảnh'), findsOneWidget);
    expect(find.text('Chọn từ thư viện'), findsOneWidget);
    expect(find.text('Hủy'), findsOneWidget);
    expect(find.text('Xóa ảnh'), findsNothing);
  });

  testWidgets('AT-14 (APP-05): đã có ảnh, "Xóa ảnh" về ảnh mặc định và gửi avatarAction REMOVE', (
    tester,
  ) async {
    when(api.getProfile).thenAnswer(
      (_) async => const Profile(
        displayName: 'Minh Anh',
        hasAvatar: true,
        avatarUrl: 'http://test/a.jpg',
        signupMethod: SignupMethod.google,
      ),
    );
    await open(tester);
    await pickBirth(tester);
    await tapAndAdvance(tester, find.text('Nữ'));
    await tapAndAdvance(tester, find.text('Hà Nội'));

    await tapAndAdvance(tester, find.text('Đổi ảnh'));
    await tapAndAdvance(tester, find.text('Xóa ảnh'));
    await tapAndAdvance(tester, next());

    final sent =
        verify(() => api.completeProfile(captureAny())).captured.single as CompleteProfileRequest;
    expect(sent.avatarAction, AvatarAction.remove);
  });

  testWidgets('AT-15 (APP-05): ảnh sai định dạng hoặc quá 10 MB thì toast MSG-05-08, giữ ảnh cũ', (
    tester,
  ) async {
    await open(tester, pick: const AvatarInvalid());

    await tapAndAdvance(tester, find.text('Thêm ảnh (không bắt buộc)'));
    await tapAndAdvance(tester, find.text('Chọn từ thư viện'));

    expect(toasts(), [msgBody(MsgCode.MSG_05_08)]);
    verifyNever(() => api.uploadAvatar(any()));
    GtToasts.instance.clear();
  });

  testWidgets('AT-16 (APP-05): đã từ chối quyền camera thì popup MSG-05-09 có "Mở Cài đặt"', (
    tester,
  ) async {
    await open(tester, pick: const AvatarPermissionDenied());

    await tapAndAdvance(tester, find.text('Thêm ảnh (không bắt buộc)'));
    await tapAndAdvance(tester, find.text('Chụp ảnh'));
    expect(find.text('Để sau'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Mở Cài đặt'));

    expect(permissions.settingsOpened, 1);
  });

  testWidgets(
    'AT-17 (APP-05): tải ảnh lên thất bại thì hồ sơ vẫn lưu không kèm ảnh, toast MSG-05-11',
    (tester) async {
      when(() => api.uploadAvatar(any())).thenThrow(problem(500, 'MSG-47-08'));
      final app = await open(tester, pick: AvatarPicked(_png));
      await fillValid(tester);
      await tapAndAdvance(tester, find.text('Thêm ảnh (không bắt buộc)'));
      await tapAndAdvance(tester, find.text('Chọn từ thư viện'));

      await tapAndAdvance(tester, next());

      final sent =
          verify(() => api.completeProfile(captureAny())).captured.single as CompleteProfileRequest;
      expect(sent.avatarAction, AvatarAction.keep);
      expect(sent.avatarKey, isNull);
      expect(toasts(), [msgBody(MsgCode.MSG_05_11)]);
      expect(app.path, Routes.app06Permissions);
      GtToasts.instance.clear();
    },
  );

  testWidgets(
    'AT-18 (APP-05): hồ sơ hợp lệ, khi đang lưu nút khóa và chỉ gửi một lần, rồi sang APP-06',
    (tester) async {
      final gate = Completer<Profile>();
      when(() => api.completeProfile(any())).thenAnswer((_) => gate.future);
      final app = await open(tester);
      await fillValid(tester);

      await tester.tap(next());
      await tester.pump();
      final loading = find.byWidgetPredicate((w) => w is GtButton && w.isLoading);
      expect(loading, findsOneWidget);
      await tester.tap(loading, warnIfMissed: false);
      await tester.pump();
      gate.complete(const Profile());
      await advance(tester);

      verify(() => api.completeProfile(any())).called(1);
      expect(app.path, Routes.app06Permissions);
    },
  );

  testWidgets(
    'AT-19 (APP-05): mất mạng khi lưu thì banner MSG-47-01, giữ nguyên thông tin đã nhập',
    (tester) async {
      when(() => api.completeProfile(any())).thenThrow(offline());
      final app = await open(tester);
      await fillValid(tester);

      await tapAndAdvance(tester, next());

      expect(app.banner, ErrorBanner.network);
      expect(
        tester.widget<EditableText>(find.byType(EditableText).first).controller.text,
        'Minh Anh',
      );
      expect(app.path, '/profile-setup');
    },
  );

  testWidgets('AT-20 (APP-05): thoát giữa chừng thì không lưu, mở lại các ô trống', (tester) async {
    await open(tester);
    await typeName(tester, 'Minh Anh');

    await tester.pumpWidget(const SizedBox());
    await open(tester);

    expect(tester.widget<EditableText>(find.byType(EditableText).first).controller.text, '');
    verifyNever(() => api.completeProfile(any()));
  });

  testWidgets('AT-21 (APP-05): Back (Android) thoát app; có bảng mở thì chỉ đóng bảng', (
    tester,
  ) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Ngày / tháng / năm'));
    await tester.binding.handlePopRoute();
    await advance(tester);
    expect(find.text('Chọn ngày sinh'), findsNothing);
    expect(platformCalls.map((c) => c.method), isNot(contains('SystemNavigator.pop')));

    await tester.binding.handlePopRoute();
    await advance(tester);

    expect(platformCalls.map((c) => c.method), contains('SystemNavigator.pop'));
    expect(app.path, '/profile-setup');
  });

  testWidgets('AT-12 (APP-06): đã đủ 3 quyền thì lưu hồ sơ xong bỏ qua APP-06, vào thẳng APP-07', (
    tester,
  ) async {
    permissions.state = AppPermissionState.granted;
    final app = await open(tester);
    await fillValid(tester);

    await tapAndAdvance(tester, next());

    verify(prefs.markOnboardingDone).called(1);
    expect(app.path, Routes.app07Home);
  });
}
