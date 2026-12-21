// Bản giả của camera, mở liên kết và bảng chia sẻ để test chạy được trên máy tính.
import 'dart:async';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Ghi lại các địa chỉ app mở ra ngoài.
class FakeUrlLauncher extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  final List<String> opened = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

/// Ghi lại những gì đưa vào bảng chia sẻ.
class FakeShare extends SharePlatform with MockPlatformInterfaceMixin {
  final List<ShareParams> shared = [];

  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.add(params);
    return const ShareResult('', ShareResultStatus.success);
  }
}

class FakePermissions extends AppPermissions {
  FakePermissions(this.state);

  AppPermissionState state;
  int settingsOpened = 0;

  @override
  Future<AppPermissionState> read(AppPermission p, {bool deniedInSession = false}) async => state;

  @override
  Future<AppPermissionState> request(AppPermission p) async => state;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Camera giả: ống kính trước và sau, "chụp" trả đường dẫn đặt sẵn.
class FakeCamera extends CameraPlatform with MockPlatformInterfaceMixin {
  bool broken = false;
  final List<CameraLensDirection> opened = [];
  final List<CameraLensDirection> shots = [];
  final List<FlashMode> flashes = [];

  @override
  Future<List<CameraDescription>> availableCameras() async {
    if (broken) throw CameraException('broken', 'không mở được');
    return [
      for (final lens in [CameraLensDirection.back, CameraLensDirection.front])
        CameraDescription(name: lens.name, lensDirection: lens, sensorOrientation: 90),
    ];
  }

  @override
  Future<int> createCameraWithSettings(
    CameraDescription description,
    MediaSettings settings,
  ) async {
    opened.add(description.lensDirection);
    return opened.length;
  }

  @override
  Future<void> initializeCamera(int cameraId, {ImageFormatGroup? imageFormatGroup}) async {}

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int cameraId) => Stream.value(
    CameraInitializedEvent(cameraId, 1280, 720, ExposureMode.auto, false, FocusMode.auto, false),
  );

  @override
  Stream<CameraClosingEvent> onCameraClosing(int cameraId) =>
      StreamController<CameraClosingEvent>().stream;

  @override
  Stream<CameraErrorEvent> onCameraError(int cameraId) =>
      StreamController<CameraErrorEvent>().stream;

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      Stream.value(const DeviceOrientationChangedEvent(DeviceOrientation.portraitUp));

  @override
  Widget buildPreview(int cameraId) => const SizedBox();

  @override
  Future<void> setFlashMode(int cameraId, FlashMode mode) async => flashes.add(mode);

  @override
  Future<XFile> takePicture(int cameraId) async {
    final lens = opened[cameraId - 1];
    shots.add(lens);
    return XFile('/khong-co/${lens.name}.jpg');
  }

  @override
  Future<void> dispose(int cameraId) async {}
}
