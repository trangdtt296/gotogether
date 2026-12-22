import 'package:dio/dio.dart';

/// APP-47 BR-10: khi hộp thoại bảo trì hoặc bắt buộc cập nhật đang hiện, app dừng mọi lệnh gọi máy
/// chủ khác. Riêng lệnh lấy cấu hình vẫn chạy để biết khi nào hết bảo trì.
class SystemBlockInterceptor extends Interceptor {
  SystemBlockInterceptor({required this.isBlocked});

  final bool Function() isBlocked;

  static const _allowedPath = '/public/app-config';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (isBlocked() && !options.path.endsWith(_allowedPath)) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: 'Bị chặn do bảo trì hoặc bắt buộc cập nhật (APP-47 BR-10)',
        ),
      );
      return;
    }
    handler.next(options);
  }
}
