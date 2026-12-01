import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/app_failure.dart';

void main() {
  test('ProblemDetail có code MSG được chuyển thành AppFailure', () {
    final req = RequestOptions(path: '/x');
    final e = DioException(
      requestOptions: req,
      response: Response(
        requestOptions: req,
        statusCode: 422,
        data: <String, dynamic>{'code': 'MSG-17-03', 'detail': 'Ngoài bán kính'},
      ),
    );
    final f = AppFailure.fromDio(e);
    expect(f.kind, FailureKind.server);
    expect(f.msgCode, 'MSG-17-03');
    expect(f.statusCode, 422);
  });

  test('Lỗi kết nối là FailureKind.network', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.connectionError,
    );
    expect(AppFailure.fromDio(e).kind, FailureKind.network);
  });
}
