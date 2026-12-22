import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_status.freezed.dart';
part 'health_status.g.dart';

/// Kết quả `GET /public/health` (HealthResponse trong contracts/openapi).
@freezed
abstract class HealthStatus with _$HealthStatus {
  const factory HealthStatus({
    @Default('UNKNOWN') String status,
    @Default('') String env,
    @Default('') String version,
  }) = _HealthStatus;

  const HealthStatus._();

  factory HealthStatus.fromJson(Map<String, dynamic> json) => _$HealthStatusFromJson(json);

  bool get isUp => status == 'UP';
}
