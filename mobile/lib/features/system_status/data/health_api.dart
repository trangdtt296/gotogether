import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../../core/network/api_client.dart';
import '../domain/health_status.dart';

/// GET /public/health – kiểm tra backend.
class HealthApi {
  HealthApi(this._dio);

  final Dio _dio;

  Future<HealthStatus> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/public/health');
      return HealthStatus.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw AppFailure.fromDio(e);
    }
  }
}

final healthApiProvider = Provider<HealthApi>((ref) => HealthApi(ref.watch(dioProvider)));

final healthStatusProvider = FutureProvider.autoDispose<HealthStatus>(
  (ref) => ref.watch(healthApiProvider).fetch(),
);
