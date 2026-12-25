import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/screens/app13_invite_screen.dart';
import 'package:mocktail/mocktail.dart';

import 'group_test_app.dart';

const _invite = GroupInvite(
  id: 7,
  name: 'Nhóm C',
  memberCount: 3,
  maxMembers: 10,
  leader: true,
  inviteCode: 'ABC234',
);

void main() {
  late MockGroupsApi api;

  setUp(() {
    api = MockGroupsApi();
    when(() => api.getInvite(7)).thenAnswer((_) async => _invite);
  });

  /// Mở màn [from] rồi mở APP-13 chồng lên, như luồng thật.
  Future<ScreenTestApp> open(WidgetTester tester, {String from = '/groups/7'}) async {
    final app = await openGroupApp(
      tester,
      api: api,
      location: from,
      screens: {'/groups/:id/invite': const App13InviteScreen(groupId: 7)},
    );
    unawaited(app.router.push('/groups/7/invite'));
    await advance(tester);
    return app;
  }

  testWidgets('AT-01 (APP-13): "Sao chép mã" chép vào bộ nhớ tạm và hiện MSG-13-01', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    await open(tester);

    await tester.tap(find.text('Sao chép mã'));
    await tester.pump();

    expect(copied, 'ABC234');
    expect(toasts(), [
      msgBody(MsgCode.MSG_13_01, {'mã': 'ABC234'}),
    ]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-02 (APP-13): nhóm đủ người thì MSG-13-05 thay nút sao chép', (tester) async {
    when(() => api.getInvite(7)).thenAnswer((_) async => _invite.copyWith(memberCount: 10));

    await open(tester);

    expect(find.textContaining('Nhóm đã đủ 10 thành viên'), findsOneWidget);
    expect(find.text('Sao chép mã'), findsNothing);
  });

  testWidgets('AT-04 (APP-13): mở từ APP-15 thì "Xong" về APP-15', (tester) async {
    final app = await open(tester);

    await tester.tap(find.text('Xong'));
    await advance(tester);

    expect(app.path, '/groups/7');
  });

  testWidgets('AT-05 (APP-13): mất mạng thì khu mã để rỗng, hiện banner MSG-47-01', (tester) async {
    when(() => api.getInvite(7)).thenThrow(offline());

    final app = await open(tester);

    expect(app.banner, ErrorBanner.network);
    expect(find.text('ABC234'), findsNothing);
    expect(find.text('Sao chép mã'), findsNothing);
  });
}
