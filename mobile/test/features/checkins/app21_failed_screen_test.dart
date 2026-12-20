import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/screens/app21_failed_screen.dart';
import 'package:gotogether/features/missions/data/missions_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements MissionsApi;

void main() {
  late _Api api;

  setUp(() {
    api = _Api();
    when(() => api.getMission(5)).thenThrow(offline());
  });

  Future<ScreenTestApp> open(
    WidgetTester tester,
    String code, [
    Map<String, dynamic> params = const {},
  ]) => openScreenApp(
    tester,
    location: '/failed',
    screens: {
      '/failed': App21FailedScreen(
        args: App21Args(missionId: 5, groupId: 3, code: code, params: params),
      ),
    },
    overrides: [missionsApiProvider.overrideWithValue(api)],
  );

  /// Mở lại màn với lý do [code], bấm nút thứ [button] và trả về đường dẫn đến.
  Future<String> destination(WidgetTester tester, String code, int button) async {
    await tester.pumpWidget(const SizedBox());
    final app = await open(tester, code);
    await tapAndAdvance(tester, find.text(msgInfo(code).buttonLabels[button]));
    return app.path;
  }

  testWidgets('AT-01 (APP-21): ngoài bán kính thì ghi khoảng cách, "Thử lại" mở APP-17', (
    tester,
  ) async {
    final app = await open(tester, MsgCode.MSG_21_01, {'x': 250, 'bán kính': 100});
    expect(find.textContaining('250 m'), findsOneWidget);
    expect(find.textContaining('100 m'), findsOneWidget);
    expect(find.text('Mở bản đồ'), findsOneWidget);

    await tapAndAdvance(tester, find.text('Thử lại'));

    expect(app.path, '/missions/5/checkin');
  });

  testWidgets('AT-02 (APP-21): giả lập vị trí thì "Thử lại" mở APP-17, "Để sau" về APP-09', (
    tester,
  ) async {
    expect(await destination(tester, MsgCode.MSG_21_03, 0), '/missions/5/checkin');
    expect(await destination(tester, MsgCode.MSG_21_03, 1), '/missions/5');
  });

  testWidgets('AT-03 (APP-21): hết 2 phút thì làm lại từ đầu bao nhiêu lần cũng được', (
    tester,
  ) async {
    for (var i = 0; i < 3; i++) {
      expect(await destination(tester, MsgCode.MSG_21_04, 0), '/missions/5/checkin');
    }
  });

  testWidgets('AT-04 (APP-21): hết hạn hoặc sát hạn chỉ có nút "Về trang chủ"', (tester) async {
    for (final code in [MsgCode.MSG_21_05, MsgCode.MSG_21_12]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, code);
      expect(find.text(msgBody(code)), findsOneWidget);
      expect(msgInfo(code).buttonLabels, ['Về trang chủ']);
      expect(await destination(tester, code, 0), '/home');
    }
  });

  testWidgets('AT-05 (APP-21): người khác gửi trước thì ghi tên, giờ, "Xem tem" mở APP-23', (
    tester,
  ) async {
    final app = await open(tester, MsgCode.MSG_21_06, {'Tên': 'Gia Hân', 'giờ': '09:15'});
    expect(find.textContaining('Gia Hân'), findsOneWidget);
    expect(find.textContaining('09:15'), findsOneWidget);

    await tapAndAdvance(tester, find.text('Xem tem của nhóm'));

    expect(app.path, '/missions/5/stamp');
  });

  testWidgets('AT-06 (APP-21): không còn trong nhóm thì "Về trang chủ" mở APP-07', (tester) async {
    expect(await destination(tester, MsgCode.MSG_21_07, 0), '/home');
  });

  testWidgets('AT-07 (APP-21): nhóm còn 1 người thì "Mời thêm bạn" mở APP-13', (tester) async {
    expect(await destination(tester, MsgCode.MSG_21_10, 0), '/groups/3/invite');
  });

  testWidgets('AT-08 (APP-21): máy chủ lỗi thì "Thử lại" mở APP-17, "Để sau" về APP-09', (
    tester,
  ) async {
    expect(await destination(tester, MsgCode.MSG_21_09, 0), '/missions/5/checkin');
    expect(await destination(tester, MsgCode.MSG_21_09, 1), '/missions/5');
  });

  testWidgets('AT-09 (APP-21): Back của máy với mọi lý do đều về APP-09', (tester) async {
    for (final code in [MsgCode.MSG_21_01, MsgCode.MSG_21_05, MsgCode.MSG_21_06]) {
      await tester.pumpWidget(const SizedBox());
      final app = await open(tester, code);

      await tester.binding.handlePopRoute();
      await advance(tester);

      expect(app.path, '/missions/5', reason: code);
    }
  });
}
