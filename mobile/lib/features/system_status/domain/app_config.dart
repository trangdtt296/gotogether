import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_config.freezed.dart';
part 'app_config.g.dart';

/// Phản hồi cấu hình hệ thống từ `/public/app-config` (APP-01 BR-11, APP-47).
@freezed
abstract class AppConfig with _$AppConfig {
  const factory AppConfig({
    required MaintenanceConfig maintenance,
    required VersionConfig version,
    required SplashConfig splash,
    required ConfigScheduleConfig configSchedule,
  }) = _AppConfig;

  factory AppConfig.fromJson(Map<String, dynamic> json) => _$AppConfigFromJson(json);
}

@freezed
abstract class MaintenanceConfig with _$MaintenanceConfig {
  const factory MaintenanceConfig({required bool enabled, DateTime? endAt}) = _MaintenanceConfig;

  factory MaintenanceConfig.fromJson(Map<String, dynamic> json) =>
      _$MaintenanceConfigFromJson(json);
}

@freezed
abstract class VersionConfig with _$VersionConfig {
  const factory VersionConfig({
    required String minVersion,
    required String latestVersion,
    String? storeUrl,
  }) = _VersionConfig;

  factory VersionConfig.fromJson(Map<String, dynamic> json) => _$VersionConfigFromJson(json);
}

@freezed
abstract class SplashConfig with _$SplashConfig {
  const factory SplashConfig({required int minDisplayMs, required int maxWaitMs}) = _SplashConfig;

  factory SplashConfig.fromJson(Map<String, dynamic> json) => _$SplashConfigFromJson(json);
}

@freezed
abstract class ConfigScheduleConfig with _$ConfigScheduleConfig {
  const factory ConfigScheduleConfig({required int refreshMinutes, required int resumeMinutes}) =
      _ConfigScheduleConfig;

  factory ConfigScheduleConfig.fromJson(Map<String, dynamic> json) =>
      _$ConfigScheduleConfigFromJson(json);
}
