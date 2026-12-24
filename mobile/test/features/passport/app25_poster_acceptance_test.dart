// APP-25 AT-01 → AT-16: poster cuối mùa của riêng người dùng.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/data/poster_api.dart';
import 'package:gotogether/features/passport/domain/poster_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app25_poster_controller.dart';
import 'package:gotogether/features/passport/presentation/screens/app25_poster_screen.dart';
import 'package:gotogether/features/passport/presentation/widgets/poster_canvas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

class _Api extends Mock implements PosterApi;

class _Saver extends Mock implements PhotoSaver;

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

PosterPhoto _photo(int id, {String difficulty = 'EASY'}) =>
    PosterPhoto(stampId: id, missionId: id + 100, difficulty: difficulty, weekNo: id);

PosterData _poster({
  int stampCount = 5,
  bool finalized = false,
  PosterAspect aspect = PosterAspect.portrait,
  List<PosterPhoto>? photos,
  List<int>? auto,
  List<int>? selected,
  List<PosterTemplate> templates = const [PosterTemplate(id: 1, name: 'Cơ bản')],
  int? templateId,
  PosterGroup? group = const PosterGroup(name: 'Đi Là Chụp', rank: 5),
}) {
  final list = photos ?? [for (var i = 1; i <= 6; i++) _photo(i)];
  return PosterData(
    cityId: 2,
    cityName: 'Đà Nẵng',
    seasonId: 5,
    seasonName: 'Mùa 3',
    finalized: finalized,
    displayName: 'Minh Anh',
    stampCount: stampCount,
    rareStampCount: 0,
    minStamps: 2,
    unlocked: stampCount >= 2,
    group: group,
    aspect: aspect,
    autoStampIds: auto ?? [for (final p in list.take(4)) p.stampId],
    selectedStampIds: selected,
    photos: list,
    templates: templates,
    templateId: templateId,
  );
}

void main() {
  late _Api api;
  late _Saver saver;
  late List<Uint8List> shared;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(Colors.white);
    registerFallbackValue(
      const PosterSettingBody(cityId: 2, seasonId: 5, aspect: PosterAspect.portrait),
    );
  });

  setUp(() {
    api = _Api();
    saver = _Saver();
    shared = [];
    when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
        .thenAnswer((_) async => _poster());
    when(() => api.getPhoto(any(), thumb: any(named: 'thumb'))).thenAnswer((_) async => _png);
    when(() => api.saveSetting(any())).thenAnswer((i) async {
      final body = i.positionalArguments.first as PosterSettingBody;
      return _poster(aspect: body.aspect, selected: body.selectedStampIds);
    });
    when(
      () => saver.save(
        any(),
        logoColor: any(named: 'logoColor'),
        withLogo: any(named: 'withLogo'),
      ),
    ).thenAnswer((_) async => SaveResult.saved);
  });

  Future<ScreenTestApp> open(WidgetTester tester) => openScreenApp(
    tester,
    location: '/poster',
    screens: {'/poster': const App25PosterScreen(cityId: 2), Routes.app07Home: const SizedBox()},
    overrides: [
      posterApiProvider.overrideWithValue(api),
      photoSaverProvider.overrideWithValue(saver),
      posterBackgroundProvider.overrideWithValue(
        (url) => url.contains('broken') ? MemoryImage(Uint8List(4)) : MemoryImage(_png),
      ),
      posterSharerProvider.overrideWithValue((png) async => shared.add(png)),
    ],
  );

  Finder inCanvas(Finder f) => find.descendant(of: find.byType(PosterCanvas), matching: f);

  double previewRatio(WidgetTester tester) {
    final box = tester.getSize(find.byType(PosterCanvas));
    return box.width / box.height;
  }

  /// Chạy xuất ảnh thật (cần vòng lặp sự kiện thật) rồi dựng lại khung hình.
  Future<void> exportWith(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    // Mẫu có ảnh nền chờ thêm một khung hình trước khi chụp
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await advance(tester);
  }

  testWidgets(
    'AT-01 (APP-25): 1 tem thì poster khóa, "Còn 1 nhiệm vụ nữa", tiến độ, nút xem nhiệm vụ',
    (tester) async {
      when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
          .thenAnswer((_) async => _poster(stampCount: 1));
      final app = await open(tester);

      expect(find.text('Còn 1 nhiệm vụ nữa'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(
        tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,
        0.5,
      );
      expect(find.text('Tải về'), findsNothing);
      await tapAndAdvance(tester, find.text('Xem nhiệm vụ tuần này'));
      expect(app.path, Routes.app07Home);
    },
  );

  testWidgets('AT-02 (APP-25): đủ tem thì có poster 9:16, mẫu Cơ bản, MSG-25-05 và các nút', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(PosterCanvas), findsOneWidget);
    expect(previewRatio(tester), closeTo(9 / 16, 0.001));
    expect(find.text(msgBody(MsgCode.MSG_25_05)), findsOneWidget);
    for (final t in ['Khổ poster', '9:16', '1:1', 'Đổi ảnh', 'Cơ bản', 'Tải về', 'Chia sẻ']) {
      expect(find.text(t), findsWidgets, reason: t);
    }
  });

  testWidgets('AT-03 (APP-25): mùa đang chạy ghi "Mùa 3, đang diễn ra"', (tester) async {
    await open(tester);

    expect(inCanvas(find.text('Mùa 3, đang diễn ra')), findsOneWidget);
    expect(inCanvas(find.text('5')), findsOneWidget);
  });

  testWidgets('AT-04 (APP-25): mùa đã chốt ghi "Tổng kết mùa 3"', (tester) async {
    when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
        .thenAnswer((_) async => _poster(finalized: true));
    await open(tester);

    expect(inCanvas(find.text('Tổng kết mùa 3')), findsOneWidget);
    expect(inCanvas(find.textContaining('đang diễn ra')), findsNothing);
  });

  testWidgets(
    'AT-05 (APP-25): poster có tên, mùa, thành phố, tem, nhóm tốt nhất, logo; không thông tin người khác',
    (tester) async {
      await open(tester);

      expect(inCanvas(find.text('của Minh Anh')), findsOneWidget);
      expect(inCanvas(find.text('Đà Nẵng')), findsOneWidget);
      expect(inCanvas(find.text('Nhóm Đi Là Chụp · Hạng 5')), findsOneWidget);
      expect(inCanvas(find.byType(GtLogo)), findsOneWidget);
      // Chỉ có tên hiển thị của chính người dùng
      expect(inCanvas(find.textContaining('Bình')), findsNothing);
    },
  );

  testWidgets(
    'AT-06 (APP-25): nhóm giải tán lấy hạng đã chốt; chưa có nhóm xếp hạng thì bỏ dòng nhóm',
    (tester) async {
      when(() => api.getPoster(2, seasonId: any(named: 'seasonId'))).thenAnswer(
        (_) async => _poster(finalized: true, group: const PosterGroup(name: 'Cùng Đi', rank: 3)),
      );
      await open(tester);
      expect(inCanvas(find.text('Nhóm Cùng Đi · Hạng 3')), findsOneWidget);

      when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
          .thenAnswer((_) async => _poster(group: null));
      await open(tester);
      expect(inCanvas(find.textContaining('Hạng')), findsNothing);
    },
  );

  testWidgets(
    'AT-07 (APP-25): dùng đúng các ảnh app tự chọn theo thứ tự (khó trước, mỗi tuần 1 ảnh)',
    (tester) async {
      final photos = [
        _photo(1),
        _photo(2, difficulty: 'HARD'),
        _photo(3),
        _photo(4, difficulty: 'MEDIUM'),
      ];
      when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
          .thenAnswer((_) async => _poster(photos: photos, auto: [2, 4, 1, 3]));
      await open(tester);

      final requested = verify(() => api.getPhoto(captureAny(), thumb: any(named: 'thumb')))
          .captured;
      expect(requested, [2, 4, 1, 3]);
    },
  );

  testWidgets('AT-08 (APP-25): đổi sang 1:1 thì dùng 3 ảnh và lưu khổ; đổi lại 9:16 dùng 4 ảnh', (
    tester,
  ) async {
    await open(tester);
    expect(inCanvas(find.byType(Image)), findsNWidgets(4));

    await tapAndAdvance(tester, find.text('1:1'));
    expect(previewRatio(tester), closeTo(1, 0.001));
    expect(inCanvas(find.byType(Image)), findsNWidgets(3));
    var body = verify(() => api.saveSetting(captureAny())).captured.last as PosterSettingBody;
    expect(body.aspect, PosterAspect.square);

    await tapAndAdvance(tester, find.text('9:16'));
    expect(previewRatio(tester), closeTo(9 / 16, 0.001));
    expect(inCanvas(find.byType(Image)), findsNWidgets(4));
    body = verify(() => api.saveSetting(captureAny())).captured.last as PosterSettingBody;
    expect(body.aspect, PosterAspect.portrait);
  });

  testWidgets('AT-09 (APP-25): thiếu ảnh thì dùng ít ảnh hơn, phần trống là con tem', (
    tester,
  ) async {
    when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
        .thenAnswer((_) async => _poster(photos: [_photo(1), _photo(2)]));
    await open(tester);

    expect(inCanvas(find.byType(Image)), findsNWidgets(2));
    expect(
      inCanvas(find.byWidgetPredicate((w) => w is GtIcon && w.name == GtIconName.star)),
      findsNWidgets(2),
    );
  });

  testWidgets('AT-10 (APP-25): đủ 4 ảnh mà bấm ảnh thứ 5 thì MSG-25-04; bỏ 1 ảnh thì "Xong" khóa', (
    tester,
  ) async {
    await open(tester);
    await tapAndAdvance(tester, find.text('Đổi ảnh'));

    expect(find.text('Đã chọn 4/4'), findsOneWidget);
    await tapAndAdvance(tester, find.bySemanticsLabel('Ảnh tuần 5'));
    expect(toasts(), [
      msgBody(MsgCode.MSG_25_04, {'số': '4'}),
    ]);
    expect(find.text('Đã chọn 4/4'), findsOneWidget);

    await tapAndAdvance(tester, find.bySemanticsLabel(RegExp('Ảnh tuần 1, vị trí 1')));
    expect(find.text('Đã chọn 3/4'), findsOneWidget);
    expect(tester.widget<GtButton>(find.widgetWithText(GtButton, 'Xong')).onPressed, isNull);

    // Ảnh mới chọn nhận số thứ tự kế tiếp
    await tapAndAdvance(tester, find.bySemanticsLabel('Ảnh tuần 5'));
    expect(find.bySemanticsLabel(RegExp('Ảnh tuần 5, vị trí 4')), findsOneWidget);
    expect(tester.widget<GtButton>(find.widgetWithText(GtButton, 'Xong')).onPressed, isNotNull);
  });

  testWidgets(
    'AT-11 (APP-25): "Xong" áp dụng ảnh và thứ tự đã chọn; "Tự chọn lại" về ảnh app chọn',
    (tester) async {
      await open(tester);
      await tapAndAdvance(tester, find.text('Đổi ảnh'));
      await tapAndAdvance(tester, find.bySemanticsLabel(RegExp('Ảnh tuần 1, vị trí 1')));
      await tapAndAdvance(tester, find.bySemanticsLabel('Ảnh tuần 6'));
      await tapAndAdvance(tester, find.text('Xong'));

      var body = verify(() => api.saveSetting(captureAny())).captured.last as PosterSettingBody;
      expect(body.selectedStampIds, [2, 3, 4, 6]);
      expect(find.text('Chọn ảnh cho poster'), findsNothing);

      await tapAndAdvance(tester, find.text('Đổi ảnh'));
      await tapAndAdvance(tester, find.text('Tự chọn lại'));
      body = verify(() => api.saveSetting(captureAny())).captured.last as PosterSettingBody;
      expect(body.selectedStampIds, isNull);
    },
  );

  testWidgets(
    'AT-12 (APP-25): bảng chọn ảnh liệt kê mọi ảnh còn quyền xem, kể cả tem ở nhóm đã rời',
    (tester) async {
      // Máy chủ trả cả ảnh của tem đạt ở nhóm đã rời (BR-07)
      await open(tester);
      await tapAndAdvance(tester, find.text('Đổi ảnh'));

      for (var i = 1; i <= 6; i++) {
        expect(find.bySemanticsLabel(RegExp('^Ảnh tuần $i')), findsOneWidget, reason: 'tuần $i');
      }
    },
  );

  testWidgets('AT-13 (APP-25): MVP chỉ có mẫu Cơ bản, không có mẫu Premium khóa', (tester) async {
    final app = await open(tester);

    expect(find.text('Cơ bản'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is GtIcon && w.name == GtIconName.lock), findsNothing);
    expect(app.path, '/poster');
  });

  testWidgets(
    'AT-14 (APP-25): "Tải về" lưu ảnh PNG 1080 px kèm MSG-25-01; "Chia sẻ" mở bảng chia sẻ',
    (tester) async {
      await open(tester);

      await exportWith(tester, 'Tải về');
      final saved =
          verify(
                () => saver.save(captureAny(), logoColor: any(named: 'logoColor'), withLogo: false),
              ).captured.single
              as Uint8List;
      // PNG: chiều rộng ở byte 16-19, cao ở 20-23
      final header = ByteData.sublistView(saved);
      expect(header.getUint32(16), 1080);
      expect(header.getUint32(20), 1920);
      expect(toasts(), [msgBody(MsgCode.MSG_25_01)]);

      await exportWith(tester, 'Chia sẻ');
      expect(shared, hasLength(1));
      expect(ByteData.sublistView(shared.single).getUint32(16), 1080);
    },
  );

  testWidgets('AT-14 (APP-25): khổ 1:1 xuất 1080 × 1080', (tester) async {
    await open(tester);
    await tapAndAdvance(tester, find.text('1:1'));

    await exportWith(tester, 'Chia sẻ');

    final header = ByteData.sublistView(shared.single);
    expect(header.getUint32(16), 1080);
    expect(header.getUint32(20), 1080);
  });

  testWidgets('AT-15 (APP-25): tạo ảnh lỗi thì popup MSG-25-03, "Thử lại" tạo lại', (tester) async {
    when(
      () => saver.save(
        any(),
        logoColor: any(named: 'logoColor'),
        withLogo: any(named: 'withLogo'),
      ),
    ).thenAnswer((_) async => SaveResult.failed);
    await open(tester);

    await exportWith(tester, 'Tải về');
    expect(find.text('Chưa tạo được poster'), findsOneWidget);

    when(
      () => saver.save(
        any(),
        logoColor: any(named: 'logoColor'),
        withLogo: any(named: 'withLogo'),
      ),
    ).thenAnswer((_) async => SaveResult.saved);
    await tester.tap(find.text('Thử lại'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await advance(tester);

    expect(find.text('Chưa tạo được poster'), findsNothing);
    expect(toasts(), [msgBody(MsgCode.MSG_25_01)]);
    verify(() => saver.save(any(), logoColor: any(named: 'logoColor'), withLogo: false)).called(2);
  });

  const night = PosterTemplate(
    id: 2,
    name: 'Đêm phố',
    textTone: PosterTextTone.light,
    backgroundPortraitUrl: 'https://cdn.test/a.png',
    backgroundSquareUrl: 'https://cdn.test/b.png',
  );
  const basic = PosterTemplate(id: 1, name: 'Cơ bản');

  testWidgets(
    'AT-17 (APP-25): bấm mẫu khác thì đổi nền, màu chữ và lưu mẫu; về Cơ bản thì bỏ nền',
    (tester) async {
      when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
          .thenAnswer((_) async => _poster(templates: const [basic, night], templateId: 1));
      await open(tester);
      PosterCanvas canvas() => tester.widget<PosterCanvas>(find.byType(PosterCanvas));
      Color? cityColor() => tester.widget<Text>(inCanvas(find.text('Đà Nẵng'))).style?.color;
      expect(canvas().background, isNull);

      await tapAndAdvance(tester, find.text('Đêm phố'));
      expect(canvas().background, isNotNull);
      expect(cityColor(), GtColors.night.textPrimary);
      var body = verify(() => api.saveSetting(captureAny())).captured.last as PosterSettingBody;
      expect(body.templateId, 2);

      await tapAndAdvance(tester, find.text('Cơ bản'));
      expect(canvas().background, isNull);
      body = verify(() => api.saveSetting(captureAny())).captured.last as PosterSettingBody;
      expect(body.templateId, 1);
    },
  );

  testWidgets('AT-17 (APP-25): mẫu có ảnh nền xuất được; ảnh nền lỗi thì MSG-25-03, không lưu', (
    tester,
  ) async {
    when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
        .thenAnswer((_) async => _poster(templates: const [basic, night], templateId: 2));
    await open(tester);
    await exportWith(tester, 'Chia sẻ');
    expect(shared, hasLength(1));

    when(() => api.getPoster(2, seasonId: any(named: 'seasonId'))).thenAnswer(
      (_) async => _poster(
        templates: [night.copyWith(backgroundPortraitUrl: 'https://cdn.test/broken.png')],
        templateId: 2,
      ),
    );
    await open(tester);
    await exportWith(tester, 'Chia sẻ');
    expect(find.text('Chưa tạo được poster'), findsOneWidget);
    expect(shared, hasLength(1));
  });

  testWidgets('AT-16 (APP-25): chỉ gửi khổ và ảnh của chính mình; poster người khác không bị đổi', (
    tester,
  ) async {
    await open(tester);
    await tapAndAdvance(tester, find.text('1:1'));

    // Lệnh lưu chỉ mang thành phố, mùa, khổ, ảnh: không có mã người dùng khác
    final body = verify(() => api.saveSetting(captureAny())).captured.single as PosterSettingBody;
    expect(body.toJson().keys, containsAll(['cityId', 'seasonId', 'aspect']));
    expect(body.toJson().keys.where((k) => k.toLowerCase().contains('user')), isEmpty);

    // Thành viên B mở poster của mình: máy chủ trả khổ riêng của B (9:16)
    when(() => api.getPoster(2, seasonId: any(named: 'seasonId')))
        .thenAnswer((_) async => _poster());
    await open(tester);
    expect(previewRatio(tester), closeTo(9 / 16, 0.001));
  });
}
