import 'package:dio/dio.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/storage/token_storage.dart';

/// Gắn access token vào header; gặp 401 thì đổi refresh token lấy cặp token mới
/// (`POST /auth/refresh`) rồi gửi lại yêu cầu một lần (APP-03 BR-09).
///
/// Là [QueuedInterceptor] nên nhiều yêu cầu cùng gặp 401 chỉ làm mới một lần: yêu cầu
/// đến sau thấy token đã đổi thì gửi lại luôn. Làm mới thất bại thì xóa token và trả
/// lỗi 401 (mã MSG-01-04) và gọi `onSessionExpired` để app đưa người dùng về APP-03. Tài khoản bị
/// admin khóa thì máy chủ trả 403 mã MSG-01-05 (ADM-16 BR-01).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._dio, {Dio? refreshDio, this.onSessionExpired})
    : _refreshDio = refreshDio ?? Dio(refreshOptions(_dio.options));

  final TokenStorage _tokens;

  /// Gọi một lần khi máy chủ từ chối refresh token (phiên hết hạn / bị hủy). Các yêu cầu xếp hàng
  /// sau đó thấy token đã xóa nên không gọi lại.
  final void Function({required bool accountLocked})? onSessionExpired;

  /// Dio chính; gửi lại yêu cầu qua [_retryDio], không gọi thẳng Dio này trong [onError].
  final Dio _dio;

  /// Dio riêng, không gắn interceptor này, để gọi `/auth/refresh`.
  final Dio _refreshDio;

  /// Cấu hình của Dio làm mới: cùng địa chỉ, timeout, header với Dio chính. Bắt buộc có timeout:
  /// interceptor này xếp hàng mọi lỗi 401, một lần làm mới treo sẽ làm treo mọi yêu cầu khác.
  static BaseOptions refreshOptions(BaseOptions main) => main.copyWith();

  static const refreshPath = '/auth/refresh';
  static const _retriedKey = 'auth_retried';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // API /auth/* mở công khai; kèm token cũ đã hết hạn thì máy chủ trả 401 ngay, không đăng nhập
    // lại được
    if (!options.path.startsWith('/auth/')) {
      final token = await _tokens.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.path.startsWith('/auth/') ||
        request.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final usedToken = request.headers['Authorization'];
    final current = await _tokens.readAccessToken();
    final alreadyRefreshed = current != null && 'Bearer $current' != usedToken;
    if (!alreadyRefreshed && !await _refresh()) {
      return handler.next(err);
    }

    try {
      final token = await _tokens.readAccessToken();
      request.headers['Authorization'] = 'Bearer $token';
      request.extra[_retriedKey] = true;
      // Form đã gửi một lần thì luồng dữ liệu đã đọc hết, phải nhân bản mới gửi lại được
      final body = request.data;
      if (body is FormData) request.data = body.clone();
      handler.resolve(await _retryDio().fetch<dynamic>(request));
    } on DioException catch (e) {
      // Các interceptor còn lại (ghi log…) đã xử lý lỗi này ở lần gửi lại: không chạy lần hai
      handler.reject(e);
    }
  }

  /// Dio gửi lại: cùng kết nối, cấu hình và các interceptor khác của Dio chính, chỉ bỏ interceptor
  /// này. Gửi lại bằng Dio chính mà gặp lỗi thì lỗi mới xếp vào hàng đợi đang bị chính [onError]
  /// giữ: hai bên chờ nhau mãi và mọi yêu cầu lỗi sau đó cũng treo.
  Dio _retryDio() {
    final others = _dio.interceptors.where((i) => !identical(i, this)).toList();
    return Dio(_dio.options)
      ..httpClientAdapter = _dio.httpClientAdapter
      ..transformer = _dio.transformer
      ..interceptors.clear(keepImplyContentTypeInterceptor: false)
      ..interceptors.addAll(others);
  }

  Future<bool> _refresh() async {
    final refresh = await _tokens.readRefreshToken();
    if (refresh == null) return false;
    try {
      final res = await _refreshDio.post<Map<String, dynamic>>(
        refreshPath,
        data: {'refreshToken': refresh},
      );
      final data = res.data!;
      await _tokens.save(
        access: data['accessToken'] as String,
        refresh: data['refreshToken'] as String,
      );
      return true;
    } on DioException catch (e) {
      // Phiên hết hạn / bị hủy: xóa token. Lỗi mạng: giữ token để thử lại sau.
      final data = e.response?.data;
      final locked =
          e.response?.statusCode == 403 && data is Map && data['code'] == MsgCode.MSG_01_05;
      if (locked || e.response?.statusCode == 401) {
        await _tokens.clear();
        onSessionExpired?.call(accountLocked: locked);
      }
      return false;
    }
  }
}
