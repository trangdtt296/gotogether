import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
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

  group('Lỗi 4xx không có MSG (ERR_*) hiện detail của máy chủ, giống web admin', () {
    test('403 ERR_FORBIDDEN có detail thì toast detail, không bật banner', () {
      const f = AppFailure(
        kind: FailureKind.server,
        msgCode: 'ERR_FORBIDDEN',
        statusCode: 403,
        detail: 'Bạn không có quyền thực hiện thao tác này.',
      );
      final toasts = <String>[];
      expect(ErrorBanner.forUnhandled(f, toast: toasts.add), isNull);
      expect(toasts, ['Bạn không có quyền thực hiện thao tác này.']);
    });

    test('5xx, 401, 4xx không có detail hoặc có MSG thì banner máy chủ lỗi', () {
      final toasts = <String>[];
      for (final f in const [
        AppFailure(kind: FailureKind.server, statusCode: 500, detail: 'x'),
        AppFailure(kind: FailureKind.unauthorized, statusCode: 401, detail: 'x'),
        AppFailure(kind: FailureKind.server, statusCode: 400),
        AppFailure(kind: FailureKind.server, statusCode: 409, msgCode: 'MSG-03-03', detail: 'x'),
      ]) {
        expect(f.clientErrorDetail, isNull, reason: f.toString());
        expect(ErrorBanner.forUnhandled(f, toast: toasts.add), ErrorBanner.server);
      }
      expect(toasts, isEmpty);
    });
  });
}
