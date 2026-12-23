import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/network/auth_interceptor.dart';
import 'package:gotogether/core/storage/token_storage.dart';

class _MemoryTokens extends TokenStorage {
  _MemoryTokens({this.access, this.refresh}) : super(const FlutterSecureStorage());

  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> save({required String access, required String refresh}) async {
    this.access = access;
    this.refresh = refresh;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

/// Máy chủ giả: trả theo hàm [handle], ghi lại các yêu cầu đã nhận.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handle);

  final ResponseBody Function(RequestOptions options) handle;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handle(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Map<String, dynamic> body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late _MemoryTokens tokens;
  late Dio dio;
  late Dio refreshDio;
  late int expiredCount;
  late bool lockedNotice;

  void setUpDio({
    required ResponseBody Function(RequestOptions) api,
    required ResponseBody Function(RequestOptions) refresh,
  }) {
    expiredCount = 0;
    lockedNotice = false;
    dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = _FakeAdapter(api);
    refreshDio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = _FakeAdapter(refresh);
    dio.interceptors.add(
      AuthInterceptor(
        tokens,
        dio,
        refreshDio: refreshDio,
        onSessionExpired: ({required accountLocked}) {
          expiredCount++;
          lockedNotice = accountLocked;
        },
      ),
    );
  }

  test('APP-03 BR-09: gọi /auth không kèm token cũ, không bị chặn đăng nhập lại', () async {
    tokens = _MemoryTokens(access: 'stale', refresh: 'old-refresh');
    setUpDio(
      api: (o) => o.headers.containsKey('Authorization')
          ? _json(401, {'code': 'MSG-01-04'})
          : _json(200, {'ok': true}),
      refresh: (o) => _json(401, {'code': 'MSG-01-04'}),
    );

    final response = await dio.post<Map<String, dynamic>>('/auth/login');

    expect(response.statusCode, 200);
  });

  test('APP-03 BR-09: access token hết hạn thì làm mới rồi gửi lại yêu cầu', () async {
    tokens = _MemoryTokens(access: 'old-access', refresh: 'old-refresh');
    setUpDio(
      api: (o) => o.headers['Authorization'] == 'Bearer new-access'
          ? _json(200, {'ok': true})
          : _json(401, {'code': 'MSG-01-04'}),
      refresh: (o) => _json(200, {'accessToken': 'new-access', 'refreshToken': 'new-refresh'}),
    );

    final res = await dio.get<Map<String, dynamic>>('/app/me');

    expect(res.data, {'ok': true});
    expect(tokens.access, 'new-access');
    expect(tokens.refresh, 'new-refresh');
    final refreshCalls = (refreshDio.httpClientAdapter as _FakeAdapter).requests;
    expect(refreshCalls.single.path, AuthInterceptor.refreshPath);
    expect(refreshCalls.single.data, {'refreshToken': 'old-refresh'});
  });

  test('Làm mới bị từ chối thì xóa token và trả 401 MSG-01-04', () async {
    tokens = _MemoryTokens(access: 'old-access', refresh: 'revoked');
    setUpDio(
      api: (o) => _json(401, {'code': 'MSG-01-04'}),
      refresh: (o) => _json(401, {'code': 'MSG-01-04'}),
    );

    final err = await dio
        .get<dynamic>('/app/me')
        .then<Object?>((_) => null, onError: (Object e) => e);

    expect(err, isA<DioException>().having((e) => e.response?.statusCode, 'statusCode', 401));
    expect(tokens.access, isNull);
    expect(tokens.refresh, isNull);
    expect(expiredCount, 1);
    expect(lockedNotice, isFalse);
  });

  test('ADM-16 BR-01: làm mới bị từ chối vì tài khoản bị khóa thì xóa token, báo khóa', () async {
    tokens = _MemoryTokens(access: 'old-access', refresh: 'revoked');
    setUpDio(
      api: (o) => _json(401, {'code': 'MSG-01-04'}),
      refresh: (o) => _json(403, {'code': 'MSG-01-05'}),
    );

    await expectLater(dio.get<dynamic>('/app/me'), throwsA(isA<DioException>()));
    expect(tokens.refresh, isNull);
    expect(expiredCount, 1);
    expect(lockedNotice, isTrue);
  });

  test('APP-07 BR-14: nhiều yêu cầu cùng gặp phiên hết hạn chỉ báo hết phiên một lần', () async {
    tokens = _MemoryTokens(access: 'old-access', refresh: 'revoked');
    setUpDio(
      api: (o) => _json(401, {'code': 'MSG-01-04'}),
      refresh: (o) => _json(401, {'code': 'MSG-01-04'}),
    );

    await Future.wait([
      dio.get<dynamic>('/app/a').then<Object?>((_) => null, onError: (Object e) => e),
      dio.get<dynamic>('/app/b').then<Object?>((_) => null, onError: (Object e) => e),
    ]);

    expect(expiredCount, 1);
  });

  test('Lỗi mạng khi làm mới thì giữ token, không báo hết phiên', () async {
    tokens = _MemoryTokens(access: 'old-access', refresh: 'old-refresh');
    setUpDio(
      api: (o) => _json(401, {'code': 'MSG-01-04'}),
      refresh: (o) => throw DioException.connectionError(requestOptions: o, reason: 'offline'),
    );

    await expectLater(dio.get<dynamic>('/app/me'), throwsA(isA<DioException>()));
    expect(tokens.refresh, 'old-refresh');
    expect(expiredCount, 0);
  });

  test('Nhiều yêu cầu cùng gặp 401 chỉ làm mới một lần', () async {
    tokens = _MemoryTokens(access: 'old-access', refresh: 'old-refresh');
    setUpDio(
      api: (o) => o.headers['Authorization'] == 'Bearer new-access'
          ? _json(200, {'ok': true})
          : _json(401, {'code': 'MSG-01-04'}),
      refresh: (o) => _json(200, {'accessToken': 'new-access', 'refreshToken': 'new-refresh'}),
    );

    await Future.wait([dio.get<dynamic>('/app/a'), dio.get<dynamic>('/app/b')]);

    expect((refreshDio.httpClientAdapter as _FakeAdapter).requests, hasLength(1));
  });

  test('Lỗi 401 của chính /auth/... không làm mới', () async {
    tokens = _MemoryTokens(access: 'a', refresh: 'r');
    setUpDio(
      api: (o) => _json(401, {'code': 'MSG-03-03'}),
      refresh: (o) => _json(200, {'accessToken': 'x', 'refreshToken': 'y'}),
    );

    await expectLater(dio.post<dynamic>('/auth/login'), throwsA(isA<DioException>()));
    expect((refreshDio.httpClientAdapter as _FakeAdapter).requests, isEmpty);
  });

  test('Dio làm mới mặc định có timeout và địa chỉ như Dio chính', () {
    final main = BaseOptions(
      baseUrl: 'http://test',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    );
    final options = AuthInterceptor.refreshOptions(main);
    expect(options.baseUrl, 'http://test');
    expect(options.connectTimeout, const Duration(seconds: 10));
    expect(options.receiveTimeout, const Duration(seconds: 20));
  });
}
