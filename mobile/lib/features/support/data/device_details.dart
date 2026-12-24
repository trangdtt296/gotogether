import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_details.g.dart';

/// Hệ điều hành và model máy gửi kèm báo cáo (APP-43 BR-05).
@immutable
class DeviceDetails {
  const DeviceDetails({required this.os, this.model});

  /// Vd "iOS 17.5", "Android 15".
  final String os;

  /// Vd "iPhone 13", "samsung SM-S911B".
  final String? model;
}

@Riverpod(keepAlive: true)
Future<DeviceDetails> deviceDetails(Ref ref) async {
  final platform = ref.watch(clientPlatformProvider);
  final plugin = DeviceInfoPlugin();
  try {
    if (platform == ClientPlatform.ios) {
      final info = await plugin.iosInfo;
      return DeviceDetails(os: 'iOS ${info.systemVersion}', model: info.modelName);
    }
    final info = await plugin.androidInfo;
    return DeviceDetails(
      os: 'Android ${info.version.release}',
      model: '${info.manufacturer} ${info.model}',
    );
  } on Object catch (e) {
    // Không đọc được thông tin máy thì vẫn gửi được báo cáo
    debugPrint('[support] Đọc thông tin máy lỗi: $e');
    return DeviceDetails(os: platform.deviceName);
  }
}
