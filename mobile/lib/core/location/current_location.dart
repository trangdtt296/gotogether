import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'current_location.g.dart';

/// Vị trí hiện tại ở mức thành phố (APP-07 BR-01, A4). Không bao giờ hỏi quyền: chưa cấp quyền
/// hoặc không lấy được thì trả `null`.
class CurrentLocation {
  const CurrentLocation();

  Future<({double latitude, double longitude})?> read() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
        return null;
      }
      final position =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 3),
            ),
          );
      // Chỉ cần biết đang ở tỉnh nào: làm tròn ~1 km, không gửi vị trí chính xác
      double round(double v) => (v * 100).roundToDouble() / 100;
      return (latitude: round(position.latitude), longitude: round(position.longitude));
    } on Object catch (e) {
      debugPrint('[location] Không lấy được vị trí (${e.runtimeType})');
      return null;
    }
  }

  /// Vị trí chính xác để đưa bản đồ tới (APP-30 A2). Không hỏi quyền và không gửi đi đâu; chưa cấp
  /// quyền hoặc không lấy được thì trả `null`.
  Future<({double latitude, double longitude})?> readPrecise() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: Duration(seconds: 5)),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on Object catch (e) {
      debugPrint('[location] Không lấy được vị trí (${e.runtimeType})');
      return null;
    }
  }
}

@Riverpod(keepAlive: true)
CurrentLocation currentLocation(Ref ref) => const CurrentLocation();
