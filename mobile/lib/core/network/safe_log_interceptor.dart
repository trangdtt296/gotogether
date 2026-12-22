import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Ghi log gọi API ở bản dev, không lộ dữ liệu nhạy cảm (CLAUDE.md: không ghi mật khẩu, OTP, token).
///
/// - Luôn ghi: method, đường dẫn, mã HTTP, thời gian.
/// - Không bao giờ ghi header (có `Authorization`).
/// - Body của `/auth/...` (mật khẩu, OTP, token, phiên đăng ký) không ghi; đường dẫn khác ghi body
///   để tiện gỡ lỗi.
class SafeLogInterceptor extends Interceptor {
  SafeLogInterceptor({void Function(String line)? log}) : _log = log ?? debugPrint;

  final void Function(String line) _log;
  static const _startKey = 'safe_log_start';

  /// Body của đường dẫn này có thể chứa mật khẩu, OTP hoặc token (`/auth/...`, `/app/auth/...`).
  static bool isSensitive(String path) => path.contains('/auth/');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    final body = isSensitive(options.path) || options.data == null ? '' : ' ${options.data}';
    _log('[api] → ${options.method} ${options.path}$body');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final o = response.requestOptions;
    final body = isSensitive(o.path) ? '' : ' ${response.data}';
    _log('[api] ← ${response.statusCode} ${o.method} ${o.path} ${_ms(o)}ms$body');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    // Body lỗi là ProblemDetail (mã MSG, requestId), không chứa dữ liệu nhạy cảm
    final status = err.response?.statusCode?.toString() ?? err.type.name;
    _log('[api] ✗ $status ${o.method} ${o.path} ${_ms(o)}ms ${err.response?.data ?? ''}');
    handler.next(err);
  }

  static int _ms(RequestOptions o) {
    final start = o.extra[_startKey];
    return start is DateTime ? DateTime.now().difference(start).inMilliseconds : -1;
  }
}
