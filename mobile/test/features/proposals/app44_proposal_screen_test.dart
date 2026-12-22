import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:gotogether/features/proposals/presentation/screens/app44_proposal_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements ProposalsApi;

const _env = AppEnv(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
);

ProposalDetail _detail(
  ProposalStatus status, {
  String? note,
  bool free = true,
  double? lat,
  double? lng,
}) => ProposalDetail(
  id: 2,
  title: 'Đạp xe quanh hồ Tây',
  description: 'Đạp một vòng hồ buổi sáng',
  status: status,
  submittedAt: DateTime(2026, 12, 2, 10, 12),
  cityName: 'Hà Nội',
  free: free,
  address: free ? null : 'Quán A, Tây Hồ',
  latitude: lat,
  longitude: lng,
  reviewerNote: note,
);

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(() => api.getDetail(2)).thenAnswer((_) async => _detail(ProposalStatus.submitted));
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/detail',
    screens: {'/detail': const App44ProposalScreen(proposalId: 2)},
    overrides: [
      proposalsApiProvider.overrideWithValue(api),
      appEnvProvider.overrideWithValue(_env),
    ],
  );

  testWidgets('AT-01 (APP-44): "Đã gửi" hiện nội dung đã gửi và chỉ có nút "Rút đề xuất"', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Đã gửi'), findsOneWidget);
    expect(find.text('Đạp xe quanh hồ Tây'), findsOneWidget);
    expect(find.text('Đạp một vòng hồ buổi sáng'), findsOneWidget);
    expect(find.text('Hà Nội'), findsOneWidget);
    expect(find.textContaining('Gửi lúc 10:12'), findsOneWidget);
    expect(find.text('Rút đề xuất'), findsOneWidget);
    expect(find.text('Sửa và gửi lại'), findsNothing);
  });

  testWidgets('AT-02 (APP-44): có điểm ghim thì hiện bản đồ không tương tác, không có thì không', (
    tester,
  ) async {
    when(() => api.getDetail(2)).thenAnswer(
      (_) async => _detail(ProposalStatus.submitted, free: false, lat: 21.05, lng: 105.82),
    );
    await open(tester);

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Quán A, Tây Hồ'), findsOneWidget);
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.interactionOptions.flags, InteractiveFlag.none);

    await tester.pumpWidget(const SizedBox());
    when(() => api.getDetail(2)).thenAnswer((_) async => _detail(ProposalStatus.submitted));
    await open(tester);

    expect(find.byType(FlutterMap), findsNothing);
    expect(find.text('Tự do trong thành phố'), findsOneWidget);
  });

  testWidgets('AT-03 (APP-44): "Cần bổ sung" hiện ghi chú của admin và nút "Sửa và gửi lại"', (
    tester,
  ) async {
    when(
      () => api.getDetail(2),
    ).thenAnswer((_) async => _detail(ProposalStatus.needsInfo, note: 'Bạn ghi rõ địa điểm nhé'));
    await open(tester);

    expect(find.text('Cần bổ sung'), findsOneWidget);
    expect(find.text('Ghi chú của admin'), findsOneWidget);
    expect(find.text('Bạn ghi rõ địa điểm nhé'), findsOneWidget);
    expect(find.text('Sửa và gửi lại'), findsOneWidget);
    expect(find.text('Rút đề xuất'), findsNothing);
  });

  testWidgets('AT-04 (APP-44): "Từ chối" hiện lý do và không có nút nào', (tester) async {
    when(() => api.getDetail(2))
        .thenAnswer((_) async => _detail(ProposalStatus.rejected, note: 'Trùng nhiệm vụ đã có'));
    await open(tester);

    expect(find.text('Từ chối'), findsOneWidget);
    expect(find.text('Lý do từ chối'), findsOneWidget);
    expect(find.text('Trùng nhiệm vụ đã có'), findsOneWidget);
    expect(find.byType(GtButton), findsNothing);
  });

  testWidgets('AT-05 (APP-44): "Đã duyệt" không có nút "Xem nhiệm vụ" hay nút nào', (tester) async {
    when(() => api.getDetail(2)).thenAnswer((_) async => _detail(ProposalStatus.approved));
    await open(tester);

    expect(find.text('Đã duyệt'), findsOneWidget);
    expect(find.text('Xem nhiệm vụ'), findsNothing);
    expect(find.byType(GtButton), findsNothing);
  });

  testWidgets('AT-06 (APP-44): "Sửa và gửi lại" mở APP-29 với đề xuất đó', (tester) async {
    when(() => api.getDetail(2))
        .thenAnswer((_) async => _detail(ProposalStatus.needsInfo, note: 'Ghi rõ'));
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Sửa và gửi lại'));

    expect(app.path, Routes.app29Edit(2));
  });

  testWidgets('AT-07 (APP-44): rút đề xuất, đồng ý thì xóa, về APP-31, không toast', (
    tester,
  ) async {
    when(() => api.withdraw(2)).thenAnswer((_) async {});
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Rút đề xuất'));
    await tapAndAdvance(tester, find.text('Rút'));

    verify(() => api.withdraw(2)).called(1);
    expect(app.path, Routes.app31Proposals);
    expect(toasts(), isEmpty);
  });

  testWidgets('AT-08 (APP-44): rút đề xuất, không đồng ý thì giữ nguyên và ở lại', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Rút đề xuất'));
    await tapAndAdvance(tester, find.text('Hủy'));

    verifyNever(() => api.withdraw(any()));
    expect(app.path, '/detail');
    expect(find.text('Rút đề xuất'), findsOneWidget);
  });

  testWidgets(
    'AT-09 (APP-44): trạng thái vừa đổi nên không rút được thì tải lại hiện trạng thái mới',
    (tester) async {
      when(() => api.withdraw(2)).thenThrow(problem(404, 'MSG-44-03'));
      final app = await open(tester);
      when(() => api.getDetail(2))
          .thenAnswer((_) async => _detail(ProposalStatus.needsInfo, note: 'Ghi rõ'));

      await tapAndAdvance(tester, find.text('Rút đề xuất'));
      await tapAndAdvance(tester, find.text('Rút'));

      expect(app.path, '/detail');
      expect(find.text('Cần bổ sung'), findsOneWidget);
      expect(find.text('Rút đề xuất'), findsNothing);
    },
  );

  testWidgets('AT-10 (APP-44): đề xuất đã bị xóa thì popup MSG-44-03 và "Về danh sách"', (
    tester,
  ) async {
    when(() => api.getDetail(2)).thenThrow(problem(404, 'MSG-44-03'));
    final app = await open(tester);

    expect(find.text('Đề xuất không còn'), findsOneWidget);
    expect(find.text('Đề xuất này đã bị xóa khỏi hệ thống.'), findsOneWidget);
    await tapAndAdvance(tester, find.text('Về danh sách'));

    expect(app.path, Routes.app31Proposals);
  });

  testWidgets('AT-12 (APP-44): bấm Back thì về APP-31', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.byType(GtBackButton));

    expect(app.path, Routes.app31Proposals);
  });

  testWidgets('AT-13 (APP-44): mất mạng thì banner MSG-47-01, nội dung để rỗng', (tester) async {
    when(() => api.getDetail(2)).thenThrow(offline());
    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('Đạp xe quanh hồ Tây'), findsNothing);
  });

  testWidgets('AT-14 (APP-44): máy chủ lỗi thì banner MSG-47-08, nội dung để rỗng', (tester) async {
    when(() => api.getDetail(2)).thenThrow(problem(500, 'MSG-47-08'));
    final app = await open(tester);

    expect(app.banner, ErrorBanner.server);
    expect(find.text('Đạp xe quanh hồ Tây'), findsNothing);
  });

  testWidgets('AT-15 (APP-44): kéo để tải lại thì nhãn và nút theo trạng thái mới', (tester) async {
    await open(tester);
    expect(find.text('Rút đề xuất'), findsOneWidget);
    when(() => api.getDetail(2)).thenAnswer((_) async => _detail(ProposalStatus.approved));

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await advance(tester);

    expect(find.text('Đã duyệt'), findsOneWidget);
    expect(find.text('Rút đề xuất'), findsNothing);
  });
}
