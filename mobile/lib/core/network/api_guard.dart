import 'package:dio/dio.dart';
import 'package:gotogether/core/error/app_failure.dart';

/// Gọi API và đổi lỗi Dio (ProblemDetail của backend) thành [AppFailure] có mã MSG.
///
/// Dùng ở mọi provider gọi client retrofit: `guardApi(api.health)`.
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw AppFailure.fromDio(e);
  }
}
