import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/system_status/domain/health_status.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'system_status_api.g.dart';

/// API trạng thái hệ thống (contracts/openapi, tag Public). retrofit sinh phần gọi Dio.
@RestApi()
abstract class SystemStatusApi {
  factory SystemStatusApi(Dio dio, {String? baseUrl}) = _SystemStatusApi;

  /// Kiểm tra backend đang chạy.
  @GET('/public/health')
  Future<HealthStatus> health();
}

@riverpod
SystemStatusApi systemStatusApi(Ref ref) => SystemStatusApi(ref.watch(dioProvider));
