import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/features/checkins/data/checkins_api.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:gotogether/features/checkins/presentation/controllers/app19_submit_controller.dart';

class _Api implements CheckinsApi {
  _Api({this.error, this.delay = Duration.zero});
  DioException? error;
  final Duration delay;
  int? sentFaces;
  int calls = 0;

  @override
  Future<CheckinResult> checkin(int missionId, Map<String, dynamic> body) =>
      throw UnimplementedError();

  @override
  Future<SubmitResult> submit(int attemptId, int faceCount, MultipartFile photo) async {
    calls++;
    sentFaces = faceCount;
    await Future<void>.delayed(delay);
    if (error != null) throw error!;
    return SubmitResult(
      completionId: 5,
      completedAt: DateTime.utc(2026, 12, 15),
      points: 1,
      memberCount: 3,
    );
  }
}

DioException _problem(int status, String code) => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.badResponse,
  response: Response(requestOptions: RequestOptions(), statusCode: status, data: {'code': code}),
);

void main() {
  late File photoFile;
  late DualPhoto photo;
  final args = App18Args(
    missionId: 10,
    groupId: 7,
    attemptId: 9,
    deadline: DateTime.utc(2026, 12, 15, 0, 2),
  );

  setUp(() {
    photoFile = File('${Directory.systemTemp.path}/app19_test.jpg')..writeAsBytesSync([1, 2, 3]);
    photo = DualPhoto(path: photoFile.path, faceCount: 2, capturedAt: DateTime.utc(2026, 12, 15));
  });
  tearDown(() {
    if (photoFile.existsSync()) photoFile.deleteSync();
  });

  Future<SubmitOutcome> run(_Api api) {
    final c = ProviderContainer(overrides: [checkinsApiProvider.overrideWithValue(api)]);
    addTearDown(c.dispose);
    c.listen(app19SubmittingProvider, (_, _) {});
    return c.read(app19SubmittingProvider.notifier).submit(args, photo, secondsLeft: 60);
  }

  test('AC-01 (APP-19): gửi hợp lệ thì trả kết quả và gửi kèm số khuôn mặt', () async {
    final api = _Api();
    final outcome = await run(api);
    expect(outcome, isA<SubmitDone>());
    expect(api.sentFaces, 2);
  });

  test('V-06 (APP-19): mất mạng thì giữ ảnh để thử lại (MSG-19-03)', () async {
    final outcome = await run(
      _Api(
        error: DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        ),
      ),
    );
    expect(outcome, isA<SubmitNetworkError>());
    expect(photoFile.existsSync(), isTrue);
  });

  test('E4 (APP-19): máy chủ lỗi thì cho thử lại (MSG-19-04)', () async {
    expect(await run(_Api(error: _problem(500, 'ERR_INTERNAL'))), isA<SubmitServerError>());
  });

  test('V-01..V-04, V-07 (APP-19): máy chủ từ chối MSG-21-xx thì mở APP-21', () async {
    final outcome = await run(_Api(error: _problem(409, MsgCode.MSG_21_06)));
    expect(outcome, isA<SubmitRejected>());
    expect((outcome as SubmitRejected).msgCode, MsgCode.MSG_21_06);
  });

  test('V-05 (APP-19): máy chủ báo dưới 2 khuôn mặt thì quay lại chụp', () async {
    expect(await run(_Api(error: _problem(422, MsgCode.MSG_18_04))), isA<SubmitFaceReject>());
  });

  Future<SubmitOutcome> submitWith(ProviderContainer c, {int secondsLeft = 60}) =>
      c.read(app19SubmittingProvider.notifier).submit(args, photo, secondsLeft: secondsLeft);

  ProviderContainer containerFor(_Api api) {
    return ProviderContainer.test(overrides: [checkinsApiProvider.overrideWithValue(api)])
      ..listen(app19SubmittingProvider, (_, _) {});
  }

  test('AT-01 (APP-19): 2 thành viên gửi cùng lúc thì 1 người xong, người kia mở APP-21 '
      'MSG-21-06', () async {
    final first = containerFor(_Api());
    final second = containerFor(_Api(error: _problem(409, MsgCode.MSG_21_06)));

    final outcomes = await Future.wait([submitWith(first), submitWith(second)]);

    expect(outcomes.first, isA<SubmitDone>());
    expect((outcomes.last as SubmitRejected).msgCode, MsgCode.MSG_21_06);
  });

  test('AT-02 (APP-19): còn 0:01, ảnh tải chậm thì app vẫn chờ máy chủ và mở APP-20', () async {
    final api = _Api(delay: const Duration(milliseconds: 1200));

    final outcome = await submitWith(containerFor(api), secondsLeft: 1);

    expect(outcome, isA<SubmitDone>());
    expect(api.calls, 1);
  });

  test('AT-03 (APP-19): mất mạng rồi "Thử lại" sau hạn thì mở APP-21 MSG-21-04', () async {
    final api = _Api(
      error: DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError),
    );
    final c = containerFor(api);
    expect(await submitWith(c, secondsLeft: 5), isA<SubmitNetworkError>());

    api.error = _problem(409, MsgCode.MSG_21_04);
    final outcome = await submitWith(c, secondsLeft: 0);

    expect((outcome as SubmitRejected).msgCode, MsgCode.MSG_21_04);
    expect(api.calls, 2);
  });

  test('AT-06 (APP-19): người gửi vừa bị xóa khỏi nhóm thì mở APP-21 MSG-21-07', () async {
    final outcome = await submitWith(containerFor(_Api(error: _problem(403, MsgCode.MSG_21_07))));

    expect((outcome as SubmitRejected).msgCode, MsgCode.MSG_21_07);
  });
}
