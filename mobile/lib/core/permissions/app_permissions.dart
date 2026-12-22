import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_permissions.g.dart';

/// 3 quyền app cần (APP-06): vị trí khi dùng app, camera, thông báo.
enum AppPermission {
  location('location'),
  camera('camera'),
  notification('notification');

  AppPermission(this.analyticsValue);

  final String analyticsValue;
}

/// Trạng thái thẻ quyền (APP-06 BR-06).
enum AppPermissionState {
  /// Chưa hỏi, hoặc Android còn được hỏi lại (BR-05): nút "Cho phép".
  notAsked('not_asked'),

  /// MSG-06-01 "Đã cho phép".
  granted('granted'),

  /// MSG-06-02 "Đã từ chối" + "Mở Cài đặt".
  denied('denied'),

  /// MSG-06-03 "Cần vị trí chính xác" + "Mở Cài đặt" (chỉ vị trí, A3).
  approximate('approximate');

  AppPermissionState(this.analyticsValue);

  final String analyticsValue;
}

/// Đọc và xin quyền của hệ điều hành. Không lưu trạng thái quyền trên máy: mỗi lần mở / quay lại
/// app đều đọc lại từ hệ điều hành (APP-06 V-01, BR-08).
class AppPermissions {
  const AppPermissions();

  Permission _of(AppPermission p) => switch (p) {
    // BR-03: chỉ xin "khi dùng app", không xin "luôn luôn"
    AppPermission.location => Permission.locationWhenInUse,
    AppPermission.camera => Permission.camera,
    AppPermission.notification => Permission.notification,
  };

  /// Trạng thái hiện tại của một quyền. [deniedInSession]: người dùng vừa từ chối trong hộp thoại
  /// ở lần mở màn hình này (Android vẫn báo "chưa hỏi" sau lần từ chối đầu).
  Future<AppPermissionState> read(AppPermission p, {bool deniedInSession = false}) async {
    final status = await _of(p).status;
    return await _toState(p, status, deniedInSession: deniedInSession);
  }

  Future<Map<AppPermission, AppPermissionState>> readAll() async => {
    for (final p in AppPermission.values) p: await read(p),
  };

  /// Đủ cả 3 quyền (APP-06 A4: bỏ qua APP-06).
  Future<bool> allGranted() async =>
      (await readAll()).values.every((s) => s == AppPermissionState.granted);

  /// AC-01, BR-04: gọi hộp thoại của hệ điều hành cho đúng 1 quyền. Hệ điều hành không hiện hộp
  /// thoại (đã từ chối trước đó, E1) thì trả ngay trạng thái từ chối.
  Future<AppPermissionState> request(AppPermission p) async {
    final status = await _of(p).request();
    return await _toState(p, status, deniedInSession: true);
  }

  /// AC-02: mở trang cài đặt của GoTogether trong Cài đặt điện thoại.
  Future<bool> openSettings() => openAppSettings();

  Future<AppPermissionState> _toState(
    AppPermission p,
    PermissionStatus status, {
    required bool deniedInSession,
  }) async {
    if (status.isGranted || status.isLimited || status.isProvisional) {
      if (p == AppPermission.location && await _isApproximate()) {
        return AppPermissionState.approximate; // A3, BR-03: check-in cần vị trí chính xác
      }
      return AppPermissionState.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted || deniedInSession) {
      return AppPermissionState.denied; // BR-05, E1
    }
    return AppPermissionState.notAsked;
  }

  /// Người dùng chỉ cho vị trí gần đúng (iOS 14+, Android 12+).
  Future<bool> _isApproximate() async {
    try {
      return await Geolocator.getLocationAccuracy() == LocationAccuracyStatus.reduced;
    } on Object catch (e) {
      debugPrint('[permissions] Không đọc được độ chính xác vị trí (${e.runtimeType})');
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
AppPermissions appPermissions(Ref ref) => const AppPermissions();
