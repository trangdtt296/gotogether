import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg.dart';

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

  test('QĐ-47: params của ProblemDetail được điền vào nội dung MSG', () {
    final req = RequestOptions(path: '/x');
    final e = DioException(
      requestOptions: req,
      response: Response(
        requestOptions: req,
        statusCode: 429,
        data: <String, dynamic>{
          'code': 'MSG-03-10',
          'params': <String, dynamic>{'số phút': 15},
        },
      ),
    );
    final f = AppFailure.fromDio(e);
    expect(f.params, {'số phút': 15});
    expect(f.message, contains('15 phút'));
    expect(f.message, isNot(contains('{số phút}')));
  });

  test('fillMsgParams thay mọi chỗ trống có giá trị', () {
    expect(
      fillMsgParams('Còn {n} lần, khóa {số phút khóa} phút. {n}', {'n': 2, 'số phút khóa': 15}),
      'Còn 2 lần, khóa 15 phút. 2',
    );
  });

  test('Lỗi kết nối là FailureKind.network', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.connectionError,
    );
    expect(AppFailure.fromDio(e).kind, FailureKind.network);
  });
}
