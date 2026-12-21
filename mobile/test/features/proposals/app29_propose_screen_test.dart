import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:gotogether/features/proposals/presentation/screens/app29_propose_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements ProposalsApi;

class _Profile extends Mock implements ProfileApi;

const _title = 'Ăn bún chả phố cổ';
const _description = 'Cả nhóm cùng ăn một suất bún chả ở khu phố cổ.';

void main() {
  late _Api api;
  late _Profile profile;

  setUpAll(
    () => registerFallbackValue(
      const SaveProposalRequest(title: '', description: '', cityId: 0, free: true),
    ),
  );

  setUp(() {
    api = _Api();
    profile = _Profile();
    when(() => api.getForm(proposalId: any(named: 'proposalId')))
        .thenAnswer((_) async => const ProposalForm(weeklyLimit: 3, limitReached: false));
    when(() => api.submit(any())).thenAnswer((_) async => const ProposalCreated(id: 1));
    when(
      profile.listCities,
    ).thenAnswer((_) async => const [City(id: 1, code: 'HN', name: 'Hà Nội', shortName: 'Hà Nội')]);
    when(profile.getProfile).thenThrow(offline());
  });

  /// Màn đề xuất mở chồng lên một trang trước, để thử nút quay lại.
  Future<ScreenTestApp> open(WidgetTester tester, {int? proposalId}) async {
    final app = await openScreenApp(
      tester,
      location: '/start',
      screens: {'/start': const Scaffold(body: Text('trang trước'))},
      overrides: [
        proposalsApiProvider.overrideWithValue(api),
        profileApiProvider.overrideWithValue(profile),
      ],
      routes: [
        GoRoute(
          path: '/propose',
          builder: (_, _) => App29ProposeScreen(proposalId: proposalId),
        ),
        GoRoute(
          path: '/me/proposals/place/:cityId',
          builder: (context, _) => TextButton(
            onPressed: () => context.pop<PlaceChoice>(const PlaceChoice.free()),
            child: const Text('Chọn tự do'),
          ),
        ),
      ],
    );
    app.router.push<void>('/propose').ignore();
    await advance(tester);
    return app;
  }

  Future<void> fill(
    WidgetTester tester, {
    String title = _title,
    String description = _description,
    bool place = true,
  }) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), title);
    await tester.enterText(fields.at(1), description);
    await advance(tester);
    if (place) {
      await tester.ensureVisible(find.text('Chưa chọn'));
      await tapAndAdvance(tester, find.text('Chưa chọn'));
      await tapAndAdvance(tester, find.text('Chọn tự do'));
    }
  }

  Future<void> send(WidgetTester tester, [String label = 'Gửi đề xuất']) =>
      tapAndAdvance(tester, find.widgetWithText(GtButton, label));

  testWidgets('AT-01 (APP-29): điền đủ rồi gửi thì hiện MSG-29-05 và rời màn', (tester) async {
    await open(tester);
    await fill(tester);

    await send(tester);

    final body = verify(() => api.submit(captureAny())).captured.single as SaveProposalRequest;
    expect((body.title, body.free, body.cityId), (_title, true, 1));
    expect(toasts(), [msgBody(MsgCode.MSG_29_05)]);
    expect(find.text('trang trước'), findsOneWidget);
    GtToasts.instance.clear();
  });

  testWidgets('AT-02 (APP-29): sai độ dài, chưa chọn địa điểm thì báo dưới ô, không gửi', (
    tester,
  ) async {
    await open(tester);
    await fill(tester, title: 'Ngắn', description: 'Ngắn quá', place: false);

    await send(tester);

    for (final code in [MsgCode.MSG_29_01, MsgCode.MSG_29_02, MsgCode.MSG_29_03]) {
      expect(find.text(msgBody(code)), findsOneWidget);
    }
    verifyNever(() => api.submit(any()));
  });

  testWidgets('AT-03 (APP-29): máy chủ báo từ cấm thì hiện MSG-29-11 dưới ô mô tả', (tester) async {
    when(() => api.submit(any()))
        .thenThrow(problem(400, MsgCode.MSG_29_11, {'field': 'description'}));
    await open(tester);
    await fill(tester);

    await send(tester);

    expect(find.text(msgBody(MsgCode.MSG_29_11)), findsOneWidget);
  });

  testWidgets('AT-04 (APP-29): đề xuất trùng thì hiện MSG-29-10 dưới ô tên', (tester) async {
    when(() => api.submit(any())).thenThrow(problem(409, MsgCode.MSG_29_10));
    await open(tester);
    await fill(tester);

    await send(tester);

    expect(find.text(msgBody(MsgCode.MSG_29_10)), findsOneWidget);
    expect(find.text('trang trước'), findsNothing);
  });

  testWidgets('AT-05 (APP-29): đủ 3 đề xuất trong tuần thì hiện MSG-29-07, nút gửi khóa', (
    tester,
  ) async {
    when(() => api.getForm(proposalId: any(named: 'proposalId')))
        .thenAnswer((_) async => const ProposalForm(weeklyLimit: 3, limitReached: true));

    await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_29_07)), findsOneWidget);
    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_29_07).buttons));

    final button = find.widgetWithText(GtButton, 'Gửi đề xuất');
    expect(tester.widget<GtButton>(button).onPressed, isNull);
  });

  testWidgets('AT-06 (APP-29): thành phố không còn hoạt động thì hiện MSG-29-09', (tester) async {
    when(() => api.submit(any())).thenThrow(problem(400, MsgCode.MSG_29_09));
    await open(tester);
    await fill(tester);

    await send(tester);

    expect(find.text(msgBody(MsgCode.MSG_29_09)), findsOneWidget);
  });

  testWidgets('AT-07 (APP-29): sửa đề xuất "Cần bổ sung" có ghi chú admin, gửi lại hiện '
      'MSG-31-03', (tester) async {
    when(() => api.getForm(proposalId: 4)).thenAnswer(
      (_) async => const ProposalForm(
        weeklyLimit: 3,
        // Máy chủ luôn trả false khi sửa: gửi lại không tính vào giới hạn tuần (BR-06)
        limitReached: false,
        draft: ProposalDraft(
          id: 4,
          title: _title,
          description: _description,
          cityId: 1,
          free: true,
          reviewerNote: 'Bạn ghi rõ quán nhé',
        ),
      ),
    );
    when(() => api.resubmit(4, any())).thenAnswer((_) async {});
    await open(tester, proposalId: 4);
    expect(find.text('Admin: Bạn ghi rõ quán nhé'), findsOneWidget);
    expect(find.text(_title), findsOneWidget);

    await send(tester, 'Gửi lại');

    verify(() => api.resubmit(4, any())).called(1);
    expect(toasts(), [msgBody(MsgCode.MSG_31_03)]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-08 (APP-29): đã nhập mà quay lại thì hỏi MSG-29-06', (tester) async {
    await open(tester);
    await fill(tester, place: false);
    final labels = msgInfo(MsgCode.MSG_29_06).buttonLabels;

    await tester.binding.handlePopRoute();
    await advance(tester);
    await tapAndAdvance(tester, find.text(labels.first));
    expect(find.text(_title), findsOneWidget);

    await tester.binding.handlePopRoute();
    await advance(tester);
    await tapAndAdvance(tester, find.text(labels.last));
    expect(find.text('trang trước'), findsOneWidget);
  });

  testWidgets('AT-09 (APP-29): mất mạng khi gửi thì banner MSG-47-01, nội dung còn nguyên', (
    tester,
  ) async {
    when(() => api.submit(any())).thenThrow(offline());
    final app = await open(tester);
    await fill(tester);

    await send(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text(_title), findsOneWidget);
    expect(find.text(_description), findsOneWidget);
  });
}
