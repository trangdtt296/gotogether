import 'dart:typed_data';

import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/presentation/screens/app41_edit_profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements ProfileApi;

class _Picker extends AvatarPicker {
  _Picker(this.result);

  final AvatarPickResult result;

  @override
  Future<AvatarPickResult> pick(AvatarSource source) async => result;
}

const _profile = Profile(
  displayName: 'Minh Anh',
  birthDate: '2005-08-12',
  gender: Gender.female,
  mainCityId: 1,
  profileCompleted: true,
);

const _cities = [
  City(id: 1, code: 'HN', name: 'Hà Nội', shortName: 'Hà Nội'),
  City(id: 2, code: 'HCM', name: 'TP.HCM', shortName: 'HCM'),
];

class _FakeUpdate extends Fake implements UpdateProfileRequest;

class _FakeFile extends Fake implements MultipartFile;

void main() {
  late _Api api;

  setUpAll(() {
    registerFallbackValue(_FakeUpdate());
    registerFallbackValue(_FakeFile());
  });

  setUp(() {
    api = _Api();
    when(api.getProfile).thenAnswer((_) async => _profile);
    when(api.listCities).thenAnswer((_) async => _cities);
    when(() => api.updateProfile(any())).thenAnswer((_) async => _profile);
  });

  Future<ScreenTestApp> open(WidgetTester tester, {AvatarPickResult? pick}) async {
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {'/edit': const App41EditProfileScreen()},
      overrides: [
        profileApiProvider.overrideWithValue(api),
        if (pick != null) avatarPickerProvider.overrideWithValue(_Picker(pick)),
      ],
    );
    app.router.push<void>('/edit').ignore();
    await advance(tester);
    return app;
  }

  GtButton save(WidgetTester tester) =>
      tester.widget<GtButton>(find.widgetWithText(GtButton, 'Lưu thay đổi'));

  Future<void> typeName(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText).first, text);
    await advance(tester);
  }

  testWidgets('AT-01 (APP-41): form điền sẵn hồ sơ, ngày sinh chỉ đọc kèm hướng dẫn', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('12/08/2005'), findsOneWidget);
    expect(
      find.textContaining('Cần sửa ngày sinh? Gửi yêu cầu qua Báo cáo sự cố và Hỗ trợ'),
      findsOneWidget,
    );
    expect(find.text('Nữ'), findsOneWidget);
    expect(find.text('Hà Nội'), findsOneWidget);
  });

  testWidgets('BR-04 (APP-41): bấm "Báo cáo sự cố và Hỗ trợ" mở APP-43 với danh mục Khác', (
    tester,
  ) async {
    final app = await open(tester);

    await tester.tapOnText(find.textRange.ofSubstring('Báo cáo sự cố và Hỗ trợ'));
    await advance(tester);

    expect(app.path, '/settings/support');
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      Uri.parse(Routes.app43SupportOther).path,
    );
  });

  testWidgets('AT-02 (APP-41): chưa sửa gì thì "Lưu thay đổi" bị khóa', (tester) async {
    await open(tester);

    expect(save(tester).onPressed, isNull);
  });

  testWidgets('AT-03 (APP-41): sửa một trường thì nút bấm được, sửa lại như cũ thì khóa lại', (
    tester,
  ) async {
    await open(tester);

    await typeName(tester, 'Minh Anh B');
    expect(save(tester).onPressed, isNotNull);
    await typeName(tester, 'Minh Anh');

    expect(save(tester).onPressed, isNull);
  });

  testWidgets('AT-04 (APP-41): sửa tên hợp lệ rồi lưu thì về APP-40 với toast MSG-41-01', (
    tester,
  ) async {
    final app = await open(tester);
    await typeName(tester, 'Minh Anh B');

    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));

    final sent =
        verify(() => api.updateProfile(captureAny())).captured.single as UpdateProfileRequest;
    expect(sent.displayName, 'Minh Anh B');
    expect(app.path, '/start');
    expect(toasts(), [msgBody(MsgCode.MSG_41_01)]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-05 (APP-41): tên trống hoặc có ký tự lạ thì lỗi dưới ô, không gửi máy chủ', (
    tester,
  ) async {
    await open(tester);

    await typeName(tester, '');
    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));
    expect(find.text(msgBody(MsgCode.MSG_05_01)), findsOneWidget);

    await typeName(tester, 'Minh@Anh');
    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));
    expect(find.text(msgBody(MsgCode.MSG_05_03)), findsOneWidget);

    verifyNever(() => api.updateProfile(any()));
  });

  testWidgets('AT-06 (APP-41): ngày sinh không sửa được và không nằm trong yêu cầu lưu', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('12/08/2005'));
    await advance(tester);
    expect(find.byType(BottomSheet), findsNothing);
    await typeName(tester, 'Minh Anh B');
    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));

    final sent =
        verify(() => api.updateProfile(captureAny())).captured.single as UpdateProfileRequest;
    expect(sent.toJson().keys, isNot(contains('birthDate')));
  });

  testWidgets('AT-08 (APP-41): thoát khi có thay đổi chưa lưu thì hỏi MSG-41-02', (tester) async {
    final app = await open(tester);
    await tapAndAdvance(tester, find.text('TP.HCM'));

    await tapAndAdvance(tester, find.byType(GtBackButton));
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Ở lại'));
    expect(app.path, '/edit');

    await tapAndAdvance(tester, find.byType(GtBackButton));
    await tapAndAdvance(tester, find.text('Bỏ'));

    expect(app.path, '/start');
    verifyNever(() => api.updateProfile(any()));
  });

  testWidgets('AT-09 (APP-41): không có thay đổi thì quay lại ngay, không hỏi', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(find.text('Bỏ thay đổi?'), findsNothing);
    expect(app.path, '/start');
  });

  testWidgets('AT-10 (APP-41): ảnh tải lên thất bại thì MSG-41-05 dưới ảnh, chữ vẫn lưu được', (
    tester,
  ) async {
    when(() => api.uploadAvatar(any())).thenThrow(problem(500, 'MSG-47-08'));
    await open(tester, pick: AvatarPicked(Uint8List.fromList([1, 2, 3])));

    await tapAndAdvance(tester, find.text('Đổi ảnh').first);
    await tapAndAdvance(tester, find.text('Chọn từ thư viện'));
    expect(find.text(msgBody(MsgCode.MSG_41_05)), findsOneWidget);
    await typeName(tester, 'Minh Anh B');
    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));

    final sent =
        verify(() => api.updateProfile(captureAny())).captured.single as UpdateProfileRequest;
    expect(sent.avatarAction, AvatarAction.keep);
    expect(sent.displayName, 'Minh Anh B');
    GtToasts.instance.clear();
  });

  testWidgets('AT-11 (APP-41): mất mạng khi lưu thì banner MSG-47-01, giữ nội dung đang sửa', (
    tester,
  ) async {
    when(() => api.updateProfile(any())).thenThrow(offline());
    final app = await open(tester);
    await typeName(tester, 'Minh Anh B');

    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));

    expect(app.banner, ErrorBanner.network);
    expect(find.text('Minh Anh B'), findsOneWidget);
    expect(app.path, '/edit');
  });

  testWidgets('AT-12 (APP-41): máy chủ lỗi khi lưu thì banner MSG-47-08, giữ nội dung', (
    tester,
  ) async {
    when(() => api.updateProfile(any())).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);
    await typeName(tester, 'Minh Anh B');

    await tapAndAdvance(tester, find.widgetWithText(GtButton, 'Lưu thay đổi'));

    expect(app.banner, ErrorBanner.server);
    expect(find.text('Minh Anh B'), findsOneWidget);
  });

  testWidgets('AT-13 (APP-41): chưa tải được hồ sơ thì các ô để trống và nút Lưu khóa', (
    tester,
  ) async {
    when(api.getProfile).thenThrow(offline());
    await open(tester);

    expect(find.text('Minh Anh'), findsNothing);
    expect(save(tester).onPressed, isNull);
  });

  testWidgets('AT-14 (APP-41): không có ô tên đăng nhập, email, mật khẩu', (tester) async {
    await open(tester);

    for (final label in ['Tên đăng nhập', 'Email', 'Mật khẩu']) {
      expect(find.text(label), findsNothing, reason: label);
    }
  });
}
