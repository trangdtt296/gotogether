import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/open_app_route.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/support/data/device_details.dart';
import 'package:gotogether/features/support/data/support_api.dart';
import 'package:gotogether/features/support/data/support_photo_picker.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:gotogether/features/support/presentation/screens/app43_my_reports_screen.dart';
import 'package:gotogether/features/support/presentation/screens/app43_support_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements SupportApi;

class _Tracker extends Mock implements AnalyticsTracker;

class _Picker extends Fake implements SupportPhotoPicker {
  SupportPhotoPick next = (photos: const [], hasInvalid: false);
  final List<int> limits = [];

  @override
  Future<SupportPhotoPick> pick(int limit) async {
    limits.add(limit);
    return next;
  }
}

const _description = 'Đèn ở ngõ vào điểm check-in bị tắt.';
const _reply = 'Đội đã báo quản lý sửa đèn.';

SupportPhoto _photo() =>
    SupportPhoto(bytes: Uint8List.fromList([0xff, 0xd8, 0xff, 0]), isPng: false);

MySupportReport _report(int id, {SupportStatus status = SupportStatus.sent, String? reply}) =>
    MySupportReport(
      id: id,
      category: SupportCategory.safety,
      description: 'Nội dung $id',
      status: status,
      submittedAt: DateTime.utc(2026, 12, 23, 3),
      responseText: reply,
    );

void main() {
  late _Api api;
  late _Tracker tracker;
  late _Picker picker;
  late List<MySupportReport> reports;

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    api = _Api();
    tracker = _Tracker();
    picker = _Picker();
    reports = [];
    when(api.getMine)
        .thenAnswer((_) async => MySupportReports(accountCode: 'GT-000123', items: reports));
  });

  When<Future<SupportReportCreated>> whenSubmit() => when(
    () => api.submit(
      any(),
      requestId: any(named: 'requestId'),
      category: any(named: 'category'),
      description: any(named: 'description'),
      appVersion: any(named: 'appVersion'),
      photos: any(named: 'photos'),
      osVersion: any(named: 'osVersion'),
      deviceModel: any(named: 'deviceModel'),
    ),
  );

  /// Mã lần gửi của từng lần gọi API.
  List<String> requestIds() => verify(
    () => api.submit(
      any(),
      requestId: captureAny(named: 'requestId'),
      category: any(named: 'category'),
      description: any(named: 'description'),
      appVersion: any(named: 'appVersion'),
      photos: any(named: 'photos'),
      osVersion: any(named: 'osVersion'),
      deviceModel: any(named: 'deviceModel'),
    ),
  ).captured.cast<String>();

  Future<ScreenTestApp> open(WidgetTester tester, {SupportCategory? initial}) async {
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {
        '/start': const Scaffold(body: Text('trang trước')),
        Routes.app43Support: App43SupportScreen(initialCategory: initial),
      },
      overrides: [
        supportApiProvider.overrideWithValue(api),
        supportPhotoPickerProvider.overrideWithValue(picker),
        analyticsTrackerProvider.overrideWithValue(tracker),
        appVersionProvider.overrideWithValue('1.0.0'),
        deviceDetailsProvider.overrideWith(
          (_) async => const DeviceDetails(os: 'iOS 17.5', model: 'iPhone 13'),
        ),
      ],
      routes: [
        GoRoute(
          path: Routes.app43MyReports,
          builder: (_, s) =>
              App43MyReportsScreen(reportId: int.tryParse(s.uri.queryParameters['id'] ?? '')),
        ),
      ],
    );
    app.router.push<void>(Routes.app43Support).ignore();
    await advance(tester);
    return app;
  }

  final sendButton = find.widgetWithText(GtButton, 'Gửi báo cáo');
  bool canSend(WidgetTester tester) => tester.widget<GtButton>(sendButton).onPressed != null;

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await advance(tester);
  }

  Future<void> leaveField(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await advance(tester);
  }

  Future<void> fill(WidgetTester tester, {bool photo = false}) async {
    await tapAndAdvance(tester, find.text('Lỗi kỹ thuật ứng dụng'));
    await type(tester, _description);
    if (photo) {
      picker.next = (photos: [_photo()], hasInvalid: false);
      await tapAndAdvance(tester, find.text('Thêm ảnh'));
    }
  }

  testWidgets(
    'AT-01 (APP-43): máy chủ không phản hồi trong 15 giây thì banner MSG-47-08, giữ nội dung và '
    'ảnh, "Thử lại" dùng cùng mã lần gửi',
    (tester) async {
      whenSubmit().thenThrow(
        DioException(requestOptions: RequestOptions(), type: DioExceptionType.receiveTimeout),
      );
      final app = await open(tester);
      await fill(tester, photo: true);

      await tapAndAdvance(tester, sendButton);

      expect(supportSubmitOptions.receiveTimeout, const Duration(seconds: 15));
      expect(app.banner, ErrorBanner.server);
      expect(find.text(_description), findsOneWidget);
      expect(find.bySemanticsLabel('Xóa ảnh 1'), findsOneWidget);

      await tapAndAdvance(tester, sendButton);
      final ids = requestIds();
      expect(ids, hasLength(2));
      expect(ids.first, ids.last);

      // Sửa nội dung thì là báo cáo khác
      await type(tester, '$_description Cả tuần nay.');
      await tapAndAdvance(tester, sendButton);
      expect(requestIds().single, isNot(ids.first));
    },
  );

  testWidgets(
    'AT-02 (APP-43): đã đủ báo cáo trong 24 giờ thì hiện MSG-43-09 theo giới hạn máy chủ',
    (tester) async {
      whenSubmit().thenThrow(problem(409, MsgCode.MSG_43_09, {'số': 7}));
      await open(tester);
      await fill(tester);

      await tapAndAdvance(tester, sendButton);

      expect(find.text(msgInfo(MsgCode.MSG_43_09).title), findsOneWidget);
      expect(find.text('Mỗi ngày gửi tối đa 7 báo cáo. Bạn quay lại sau nhé.'), findsOneWidget);
      await tapAndAdvance(tester, find.text('Đã hiểu'));
      expect(find.text(_description), findsOneWidget);
    },
  );

  testWidgets('AT-03 (APP-43): bấm thông báo MSG-43-10 mở "Báo cáo của tôi" với phản hồi mở sẵn', (
    tester,
  ) async {
    reports = [_report(9), _report(8, status: SupportStatus.responded, reply: _reply)];
    final app = await open(tester);

    unawaited(openAppRoute(app.router, '/settings/support/reports?id=8'));
    await advance(tester);

    expect(find.text('Báo cáo của tôi'), findsOneWidget);
    expect(find.text('Đã phản hồi'), findsOneWidget);
    expect(find.text(_reply), findsOneWidget);
    expect(find.text('Nội dung 9'), findsNothing);
  });

  testWidgets('AC-04 (APP-43): gửi được thì về màn trước, hiện MSG-43-01, gửi kèm thông tin máy', (
    tester,
  ) async {
    whenSubmit().thenAnswer((_) async => const SupportReportCreated(id: 1));
    await open(tester);
    expect(
      find.text(
        'Tự động gửi kèm ID tài khoản (GT-000123), phiên bản app 1.0.0, iOS 17.5, iPhone 13.',
      ),
      findsOneWidget,
    );
    await fill(tester, photo: true);

    await tapAndAdvance(tester, sendButton);

    final photos = verify(
      () => api.submit(
        any(),
        requestId: any(named: 'requestId'),
        category: 'APP_BUG',
        description: _description,
        appVersion: '1.0.0',
        photos: captureAny(named: 'photos'),
        osVersion: 'iOS 17.5',
        deviceModel: 'iPhone 13',
      ),
    ).captured.single;
    expect(photos, hasLength(1));
    expect(toasts(), [msgBody(MsgCode.MSG_43_01)]);
    expect(find.text('trang trước'), findsOneWidget);
    verify(() => tracker.track('support_report_submit', {'category': 'APP_BUG', 'photo_count': 1}))
        .called(1);
    GtToasts.instance.clear();
  });

  testWidgets('BR-01, BR-09 (APP-43): MVP có 4 danh mục, ẩn thanh toán; nút gửi khóa tới khi đủ', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(GtRadio<SupportCategory>), findsNWidgets(4));
    expect(find.text('Vấn đề thanh toán hoặc vé'), findsNothing);
    expect(canSend(tester), isFalse);

    await type(tester, _description);
    expect(canSend(tester), isFalse);
    await tapAndAdvance(tester, find.text('Khác'));
    expect(canSend(tester), isTrue);
  });

  testWidgets('V-01, V-02, V-03 (APP-43): báo lỗi khi rời ô, quá 500 ký tự thì báo ngay', (
    tester,
  ) async {
    await open(tester);

    await type(tester, 'Đèn tối');
    expect(find.text(msgBody(MsgCode.MSG_43_07)), findsNothing);
    await leaveField(tester);
    expect(find.text(msgBody(MsgCode.MSG_43_07)), findsOneWidget);

    await type(tester, _description);
    expect(find.text(msgBody(MsgCode.MSG_43_07)), findsNothing);
    await leaveField(tester);
    expect(find.text(msgBody(MsgCode.MSG_43_06)), findsOneWidget);
    await tapAndAdvance(tester, find.text('Khác'));
    expect(find.text(msgBody(MsgCode.MSG_43_06)), findsNothing);

    await type(tester, 'a' * 501);
    expect(find.text(msgBody(MsgCode.MSG_43_08)), findsOneWidget);
    expect(find.text('501/500'), findsOneWidget);
    expect(canSend(tester), isFalse);
  });

  testWidgets('AC-03, V-04 (APP-43): tối đa 3 ảnh, ảnh sai báo MSG-43-05, xóa được từng ảnh', (
    tester,
  ) async {
    await open(tester);

    picker.next = (photos: [_photo(), _photo()], hasInvalid: true);
    await tapAndAdvance(tester, find.text('Thêm ảnh'));
    expect(find.text(msgBody(MsgCode.MSG_43_05)), findsOneWidget);

    picker.next = (photos: [_photo()], hasInvalid: false);
    await tapAndAdvance(tester, find.text('Thêm ảnh'));
    expect(picker.limits, [3, 1]);
    expect(find.text('Thêm ảnh'), findsNothing);
    expect(find.text(msgBody(MsgCode.MSG_43_05)), findsNothing);

    await tapAndAdvance(tester, find.bySemanticsLabel('Xóa ảnh 3'));
    expect(find.text('Thêm ảnh'), findsOneWidget);
    expect(find.bySemanticsLabel('Xóa ảnh 2'), findsOneWidget);
  });

  testWidgets('AC-05 (APP-43): đã nhập mà quay lại thì hỏi MSG-43-04; chưa nhập thì về luôn', (
    tester,
  ) async {
    final app = await open(tester, initial: SupportCategory.other);
    await type(tester, 'Đèn');
    final labels = msgInfo(MsgCode.MSG_43_04).buttonLabels;

    await tester.binding.handlePopRoute();
    await advance(tester);
    await tapAndAdvance(tester, find.text(labels.first));
    expect(find.text('Đèn'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await advance(tester);
    await tapAndAdvance(tester, find.text(labels.last));
    expect(find.text('trang trước'), findsOneWidget);

    // Danh mục chọn sẵn từ APP-41 không tính là đã nhập
    app.router.push<void>(Routes.app43Support).ignore();
    await advance(tester);
    await tester.binding.handlePopRoute();
    await advance(tester);
    expect(find.text('trang trước'), findsOneWidget);
  });

  testWidgets('E1 (APP-43): mất mạng khi gửi thì banner MSG-47-01, giữ nội dung', (tester) async {
    whenSubmit().thenThrow(offline());
    final app = await open(tester);
    await fill(tester);

    await tapAndAdvance(tester, sendButton);

    expect(app.banner, ErrorBanner.network);
    expect(find.text(_description), findsOneWidget);
  });

  testWidgets('A3 (APP-43): "Báo cáo của tôi (n)" chỉ hiện khi đã gửi, bấm dòng để xem nội dung', (
    tester,
  ) async {
    reports = [_report(1), _report(2, status: SupportStatus.closed)];
    await open(tester);

    await tapAndAdvance(tester, find.text('Báo cáo của tôi (2)'));
    expect(find.text('Đã gửi'), findsOneWidget);
    expect(find.text('Đã đóng'), findsOneWidget);
    expect(find.text('Nội dung 1'), findsNothing);
    await tapAndAdvance(tester, find.text('Đã gửi'));
    expect(find.text('Nội dung 1'), findsOneWidget);
    expect(find.text('Chưa có phản hồi.'), findsOneWidget);
  });

  test('V-04 (APP-43): chỉ nhận JPG, PNG theo nội dung file, tối đa 10 MB', () {
    expect(readSupportPhoto(Uint8List.fromList([0xff, 0xd8, 0xff, 1]))?.isPng, isFalse);
    expect(readSupportPhoto(Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]))?.isPng, isTrue);
    expect(readSupportPhoto(Uint8List.fromList([0x47, 0x49, 0x46, 0x38])), isNull);
    final big = Uint8List(supportPhotoMaxBytes + 1)..setAll(0, [0xff, 0xd8, 0xff]);
    expect(readSupportPhoto(big), isNull);
  });
}
