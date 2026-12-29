import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Thiếu cờ này thì `FirebaseMessaging.register()` luôn lỗi, máy chủ không có mã để gửi đẩy (APP-39).
void main() {
  test('APP-39: Android bật đăng ký push bằng Firebase Installation ID', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(
      manifest,
      matches(
        RegExp(
          r'<meta-data\s+android:name="firebase_messaging_installation_id_enabled"\s+android:value="true"\s*/>',
        ),
      ),
    );
  });

  test('APP-39: iOS bật đăng ký push bằng Firebase Installation ID', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, matches(RegExp(r'<key>FirebaseMessagingInstallationIdEnabled</key>\s*<true/>')));
  });
}
