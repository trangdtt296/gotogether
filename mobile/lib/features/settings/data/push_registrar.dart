import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/push/push_messaging.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'push_registrar.g.dart';

/// Báo cho máy chủ mã nhận thông báo đẩy (FID) của máy này (APP-06 mục 9, APP-42).
///
/// Chỉ đăng ký khi đã có phiên và hệ điều hành đã cho phép thông báo; xin quyền là việc của APP-06.
/// Máy chủ lọc người nhận theo 4 công tắc của APP-42 lúc gửi, nên tắt công tắc không cần gỡ mã ở đây.
/// Mọi lỗi chỉ ghi log: không có push thì app vẫn dùng bình thường.
class PushRegistrar {
  PushRegistrar(this._ref) {
    _subscription = _ref.read(pushMessagingProvider).registrations.listen((fid) {
      debugPrint('[push] Firebase đã cấp mã thiết bị, gửi lên máy chủ');
      unawaited(_upload(fid));
    });
    // APP-06 AT-15: vừa cho phép thông báo (hộp thoại quyền, Cài đặt điện thoại) thì đăng ký ngay,
    // không đợi lần mở app sau; lần gửi trước lỗi thì cũng thử lại ở đây
    final lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_registered) unawaited(sync());
      },
    );
    _ref.onDispose(() {
      lifecycle.dispose();
      unawaited(_subscription.cancel());
    });
  }

  final Ref _ref;
  late final StreamSubscription<String> _subscription;

  /// Máy chủ đã có mã của máy này trong lần chạy app hiện tại.
  bool _registered = false;

  /// Xin Firebase cấp / làm mới mã; mã mới phát qua `registrations` rồi được gửi lên máy chủ.
  Future<void> sync() async {
    try {
      final push = _ref.read(pushMessagingProvider);
      if (!push.isAvailable) {
        debugPrint(
          '[push] Bỏ qua: Firebase chưa khởi tạo (kiểm tra FIREBASE_* trong env/dev.json)',
        );
        return;
      }
      if (!await _ref.read(sessionRepositoryProvider).hasSession()) {
        debugPrint('[push] Bỏ qua: chưa đăng nhập');
        return;
      }
      final state = await const AppPermissions().read(AppPermission.notification);
      if (state != AppPermissionState.granted) {
        debugPrint('[push] Bỏ qua: quyền thông báo là ${state.analyticsValue}, chưa được cho phép');
        return;
      }
      debugPrint('[push] Đang xin mã thiết bị từ Firebase…');
      await push.register();
    } on Object catch (e) {
      debugPrint('[push] Đăng ký lỗi: $e');
    }
  }

  /// APP-42 A2: máy này thôi nhận push của tài khoản vừa đăng xuất. Gọi trước khi xóa phiên.
  Future<void> unregister() async {
    _registered = false;
    try {
      final push = _ref.read(pushMessagingProvider);
      if (!push.isAvailable) return;
      final device = await _ref.read(loginDeviceProvider.future);
      await guardApi(() => _ref.read(settingsApiProvider).unregisterDevice(device.deviceId));
      await push.unregister();
    } on Object catch (e) {
      debugPrint('[push] Gỡ đăng ký lỗi: $e');
    }
  }

  Future<void> _upload(String fid) async {
    try {
      if (!await _ref.read(sessionRepositoryProvider).hasSession()) return;
      final device = await _ref.read(loginDeviceProvider.future);
      await guardApi(
        () => _ref
            .read(settingsApiProvider)
            .registerDevice(
              RegisterDeviceRequest(
                deviceId: device.deviceId,
                platform: device.platform,
                pushToken: fid,
                appVersion: _ref.read(appVersionProvider),
              ),
            ),
      );
      _registered = true;
      debugPrint('[push] Đã lưu mã thiết bị trên máy chủ');
    } on Object catch (e) {
      debugPrint('[push] Gửi mã lên máy chủ lỗi: $e');
    }
  }
}

@Riverpod(keepAlive: true)
PushRegistrar pushRegistrar(Ref ref) {
  final registrar = PushRegistrar(ref);
  // Mở app khi đã có phiên: làm mới mã của máy
  unawaited(Future.microtask(registrar.sync));
  return registrar;
}
