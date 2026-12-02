import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/system_status/domain/app_config.dart';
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

  /// Cấu hình bảo trì, phiên bản và lịch gọi lại cho app (APP-01 BR-11, APP-47).
  @GET('/public/app-config')
  Future<AppConfig> appConfig(@Query('platform') String platform);
}

@riverpod
SystemStatusApi systemStatusApi(Ref ref) => SystemStatusApi(ref.watch(dioProvider));
