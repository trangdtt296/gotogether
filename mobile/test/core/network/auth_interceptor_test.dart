import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/network/auth_interceptor.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:mocktail/mocktail.dart';

class _Tokens extends Mock implements TokenStorage;

/// Lần đầu trả 401, lần sau 201; đọc hết nội dung gửi lên như máy chủ thật.
class _Adapter implements HttpClientAdapter {
  final List<String> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = await requestStream!.expand((b) => b).toList();
    bodies.add(utf8.decode(bytes, allowMalformed: true));
    return ResponseBody.fromString(
      '{}',
      bodies.length == 1 ? 401 : 201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('Phiên hết hạn lúc gửi form có ảnh: làm mới token rồi gửi lại đủ nội dung', () async {
    final tokens = _Tokens();
    // Token đã được yêu cầu khác làm mới trong lúc gửi
    final values = ['cu', 'moi', 'moi', 'moi'];
    when(tokens.readAccessToken).thenAnswer((_) async => values.removeAt(0));
    final adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(tokens, dio));

    final res = await dio.post<dynamic>(
      '/app/support-reports',
      data: FormData.fromMap({
        'category': 'OTHER',
        'photos': MultipartFile.fromBytes([1, 2, 3], filename: 'photo-0.jpg'),
      }),
    );

    expect(res.statusCode, 201);
    expect(adapter.bodies, hasLength(2));
    expect(adapter.bodies.last, allOf(contains('OTHER'), contains('photo-0.jpg')));
  });
}
