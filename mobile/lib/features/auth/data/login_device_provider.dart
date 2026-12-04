import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'login_device_provider.g.dart';

/// Thiết bị gửi kèm mỗi yêu cầu đăng nhập (APP-03 BR-13).
@Riverpod(keepAlive: true)
Future<LoginDevice> loginDevice(Ref ref) async {
  final id = await ref.read(localPrefsStorageProvider).readOrCreateDeviceId();
  final platform = ref.read(clientPlatformProvider);
  return LoginDevice(deviceId: id, deviceName: platform.deviceName, platform: platform.apiValue);
}
