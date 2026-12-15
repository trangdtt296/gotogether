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
  _Api({this.error});
  final DioException? error;
  int? sentFaces;
  int calls = 0;

  @override
  Future<CheckinResult> checkin(int missionId, Map<String, dynamic> body) =>
      throw UnimplementedError();

  @override
  Future<SubmitResult> submit(int attemptId, int faceCount, MultipartFile photo) async {
    calls++;
    sentFaces = faceCount;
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
}
