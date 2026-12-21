import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:gotogether/features/proposals/presentation/screens/app31_proposals_screen.dart';
import 'package:gotogether/features/proposals/presentation/screens/app44_proposal_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements ProposalsApi;

MyProposal _item(int id, ProposalStatus status, {String? note}) => MyProposal(
  id: id,
  title: 'Đề xuất $id',
  status: status,
  submittedAt: DateTime(2026, 12, id),
  reviewerNote: note,
);

ProposalDetail _detail(ProposalStatus status, {String? note}) => ProposalDetail(
  id: 2,
  title: 'Đề xuất 2',
  description: 'Mô tả đề xuất',
  status: status,
  submittedAt: DateTime(2026, 12, 2),
  cityName: 'Hà Nội',
  free: true,
  reviewerNote: note,
);

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(api.getMine).thenAnswer(
      (_) async => MyProposals(
        approvedCount: 1,
        items: [
          _item(2, ProposalStatus.submitted),
          _item(1, ProposalStatus.needsInfo, note: 'Ghi rõ quán'),
        ],
      ),
    );
  });

  Future<ScreenTestApp> open(WidgetTester tester, {String location = '/list'}) => openScreenApp(
    tester,
    location: location,
    screens: {
      '/list': const App31ProposalsScreen(),
      '/detail': const App44ProposalScreen(proposalId: 2),
    },
    overrides: [proposalsApiProvider.overrideWithValue(api)],
  );

  testWidgets('AT-01 (APP-31): số đề xuất, mới nhất ở trên, mỗi thẻ có nhãn và ghi chú', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('2 đề xuất đã gửi'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Đề xuất 2')).dy,
      lessThan(tester.getTopLeft(find.text('Đề xuất 1')).dy),
    );
    expect(find.text('Đã gửi'), findsOneWidget);
    expect(find.text('Cần bổ sung'), findsOneWidget);
    expect(find.text('Admin: Ghi rõ quán'), findsOneWidget);
  });

  testWidgets('AT-02 (APP-31): bấm thẻ mở APP-44, "+" mở APP-29', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Đề xuất 2'));
    expect(app.path, '/me/proposals/2');
    app.router.pop();
    await advance(tester);

    await tapAndAdvance(tester, find.byTooltip('Đề xuất nhiệm vụ'));
    expect(app.path, '/me/proposals/new');
  });

  testWidgets('AT-03 (APP-31): đề xuất "Đã gửi" rút được sau khi xác nhận MSG-31-02', (
    tester,
  ) async {
    when(() => api.getDetail(2)).thenAnswer((_) async => _detail(ProposalStatus.submitted));
    when(() => api.withdraw(2)).thenAnswer((_) async {});
    await open(tester, location: '/detail');

    await tapAndAdvance(tester, find.text('Rút đề xuất'));
    await tapAndAdvance(tester, find.text('Rút'));

    verify(() => api.withdraw(2)).called(1);
  });

  testWidgets('AT-04 (APP-31): "Đã duyệt", "Từ chối" không sửa, gửi lại hay rút được', (
    tester,
  ) async {
    for (final status in [ProposalStatus.approved, ProposalStatus.rejected]) {
      await tester.pumpWidget(const SizedBox());
      when(() => api.getDetail(2)).thenAnswer((_) async => _detail(status, note: 'Trùng địa điểm'));
      await open(tester, location: '/detail');

      expect(find.text('Sửa và gửi lại'), findsNothing, reason: status.name);
      expect(find.text('Rút đề xuất'), findsNothing, reason: status.name);
    }
    expect(find.textContaining('Trùng địa điểm'), findsOneWidget);
  });

  testWidgets('AT-06 (APP-31): chưa gửi đề xuất nào thì có nút "Gửi đề xuất" mở APP-29', (
    tester,
  ) async {
    when(api.getMine).thenAnswer((_) async => const MyProposals(approvedCount: 0, items: []));
    final app = await open(tester);
    expect(find.text('Bạn chưa gửi đề xuất nào.'), findsOneWidget);

    await tapAndAdvance(tester, find.text('Gửi đề xuất'));

    expect(app.path, '/me/proposals/new');
  });

  testWidgets('AT-07 (APP-31): mất mạng thì banner MSG-47-01, danh sách rỗng', (tester) async {
    when(api.getMine).thenThrow(offline());

    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('Đề xuất 2'), findsNothing);
  });
}
