import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/network/safe_log_interceptor.dart';

class _EchoAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'accessToken': 'secret-token', 'ok': true}),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late List<String> lines;
  late Dio dio;

  setUp(() {
    lines = [];
    dio = Dio(BaseOptions(baseUrl: 'http://test', headers: {'Authorization': 'Bearer abc'}))
      ..httpClientAdapter = _EchoAdapter()
      ..interceptors.add(SafeLogInterceptor(log: lines.add));
  });

  test('Không ghi body của /auth/... (mật khẩu, token) và không ghi header', () async {
    await dio.post<dynamic>('/auth/login', data: {'identifier': 'a', 'password': 'Matkhau@123'});

    final log = lines.join('\n');
    expect(log, contains('POST /auth/login'));
    expect(log, isNot(contains('Matkhau@123')));
    expect(log, isNot(contains('secret-token')));
    expect(log, isNot(contains('Bearer abc')));
  });

  test('Đường dẫn khác vẫn ghi body để gỡ lỗi', () async {
    await dio.get<dynamic>('/public/app-config');

    expect(lines.join('\n'), contains('ok: true'));
  });
}
