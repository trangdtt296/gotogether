import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/album_api.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/domain/album_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/screens/app24_album_screen.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements AlbumApi;

class _Saver extends Mock implements PhotoSaver;

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

AlbumPhoto _photo(int id, {bool hasStamp = true}) => AlbumPhoto(
  completionId: id,
  missionId: id + 100,
  difficulty: PassportDifficulty.easy,
  completedAt: DateTime(2026, 12, id),
  hasStamp: hasStamp,
);

AlbumData _album({int seasonId = 2, List<AlbumWeek>? weeks}) {
  final list =
      weeks ??
      [
        AlbumWeek(weekNo: 2, photos: [_photo(2, hasStamp: false)]),
        AlbumWeek(weekNo: 1, photos: [_photo(1)]),
      ];
  return AlbumData(
    groupId: 7,
    groupName: 'Nhóm C',
    seasonId: seasonId,
    seasons: const [
      AlbumOption(id: 2, name: 'Mùa 2'),
      AlbumOption(id: 1, name: 'Mùa 1'),
    ],
    photoCount: list.fold(0, (sum, w) => sum + w.photos.length),
    weeks: list,
  );
}

void main() {
  late _Api api;
  late _Saver saver;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(Colors.white);
  });

  setUp(() {
    api = _Api();
    saver = _Saver();
    when(() => api.getAlbum(7, seasonId: any(named: 'seasonId'))).thenAnswer((_) async => _album());
    when(() => api.getPhoto(7, any(), thumb: any(named: 'thumb'))).thenAnswer((_) async => _png);
    when(() => saver.save(any(), logoColor: any(named: 'logoColor')))
        .thenAnswer((_) async => SaveResult.saved);
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/album',
    screens: {'/album': const App24AlbumScreen(groupId: 7)},
    overrides: [
      albumApiProvider.overrideWithValue(api),
      photoSaverProvider.overrideWithValue(saver),
    ],
  );

  Finder tile(int week) => find.bySemanticsLabel('Ảnh kép tuần $week');

  testWidgets('AT-01 (APP-24): tên nhóm, số ảnh, lưới 3 cột theo tuần, mới nhất ở trên', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Nhóm C, 2 ảnh kép'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Tuần 2')).dy,
      lessThan(tester.getTopLeft(find.text('Tuần 1')).dy),
    );
    final grid = tester.widget<SliverGrid>(find.byType(SliverGrid).first);
    expect((grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount, 3);
  });

  testWidgets('AT-02 (APP-24): ảnh có tem của người xem thì mở APP-23', (tester) async {
    final app = await open(tester);

    await tapAndAdvance(tester, tile(1));

    expect(app.path, '/missions/101/stamp');
  });

  testWidgets('AT-03 (APP-24): ảnh không có tem mở màn xem ảnh chỉ có "Đóng" và "Tải ảnh"', (
    tester,
  ) async {
    await open(tester);

    await tapAndAdvance(tester, tile(2));
    expect(find.text('Ảnh kép'), findsOneWidget);
    expect(find.byTooltip('Chia sẻ'), findsNothing);
    await tapAndAdvance(tester, find.text('Tải ảnh'));

    expect(toasts(), [msgBody(MsgCode.MSG_23_01)]);
    GtToasts.instance.clear();
    await tapAndAdvance(tester, find.byTooltip('Đóng'));
    expect(find.text('Ảnh kép'), findsNothing);
  });

  testWidgets('AT-04 (APP-24): chọn mùa khác thì lưới hiện ảnh của mùa đó', (tester) async {
    when(() => api.getAlbum(7, seasonId: 1)).thenAnswer(
      (_) async => _album(
        seasonId: 1,
        weeks: [
          AlbumWeek(weekNo: 9, photos: [_photo(9)]),
        ],
      ),
    );
    await open(tester);

    await tapAndAdvance(tester, find.text('Mùa 2'));
    await tapAndAdvance(tester, find.text('Mùa 1').last);

    expect(find.text('Tuần 9'), findsOneWidget);
    expect(find.text('Tuần 2'), findsNothing);
  });

  testWidgets('AT-05 (APP-24): "Tải cả mùa" hiện tiến độ MSG-24-01, xong hiện MSG-24-02', (
    tester,
  ) async {
    final second = Completer<List<int>>();
    when(() => api.getPhoto(7, 1)).thenAnswer((_) => second.future);
    await open(tester);

    await tapAndAdvance(tester, find.text('Tải cả mùa'));
    expect(find.text(msgBody(MsgCode.MSG_24_01, {'x': 1, 'y': 2})), findsOneWidget);
    second.complete(_png);
    await advance(tester);

    expect(toasts(), [
      msgBody(MsgCode.MSG_24_02, {'y': 2}),
    ]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-06 (APP-24): mất mạng giữa chừng thì dừng; "Thử lại" chỉ tải phần còn lại', (
    tester,
  ) async {
    when(() => api.getPhoto(7, 1)).thenThrow(offline());
    final app = await open(tester);

    await tapAndAdvance(tester, find.text('Tải cả mùa'));
    expect(app.banner, ErrorBanner.network);

    when(() => api.getPhoto(7, 1)).thenAnswer((_) async => _png);
    clearInteractions(api);
    await app.container.read(systemOverlayControllerProvider).retryAction!();
    await advance(tester);

    verify(() => api.getPhoto(7, 1)).called(1);
    verifyNever(() => api.getPhoto(7, 2));
    expect(toasts(), [
      msgBody(MsgCode.MSG_24_02, {'y': 2}),
    ]);
    GtToasts.instance.clear();
  });

  testWidgets('AT-07 (APP-24): mùa chưa có ảnh thì hiện trạng thái trống', (tester) async {
    when(() => api.getAlbum(7, seasonId: any(named: 'seasonId')))
        .thenAnswer((_) async => _album(weeks: []));

    await open(tester);

    expect(find.text('Chưa có ảnh nào'), findsOneWidget);
    expect(find.text('Hoàn thành nhiệm vụ để có ảnh kép đầu tiên.'), findsOneWidget);
    expect(find.text('Tải cả mùa'), findsNothing);
  });

  testWidgets('AT-08 (APP-24): đã rời nhóm thì MSG-15-01, về APP-11, không tải ảnh', (
    tester,
  ) async {
    when(() => api.getAlbum(7, seasonId: any(named: 'seasonId')))
        .thenThrow(problem(404, MsgCode.MSG_15_01));
    final app = await open(tester);
    expect(find.text(msgBody(MsgCode.MSG_15_01)), findsOneWidget);
    verifyNever(() => api.getPhoto(7, any(), thumb: any(named: 'thumb')));

    await tapAndAdvance(tester, find.text(msgInfo(MsgCode.MSG_15_01).buttons));

    expect(app.path, '/groups');
  });
}
