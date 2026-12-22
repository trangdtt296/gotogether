import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'push_messaging.g.dart';

/// Push notification qua Firebase Cloud Messaging (KAN-16); iOS nhận qua APNs.
///
/// FCM gửi thẳng tới Firebase Installation ID (FID): sau [register], FID phát qua [registrations]
/// để gửi lên máy chủ (lưu ở `user_device.push_token`). Lúc nào xin quyền, gửi FID lên API nào là
/// việc của tính năng thông báo (APP-39, APP-42), không làm ở đây.
abstract interface class PushMessaging {
  /// Có gửi / nhận push được không (đã cấu hình Firebase cho flavor này).
  bool get isAvailable;

  /// Xin quyền hiện thông báo của hệ điều hành; `true` khi người dùng cho phép.
  Future<bool> requestPermission();

  /// Đăng ký nhận push; FID mới phát qua [registrations].
  Future<void> register();

  /// Hủy đăng ký (vd khi đăng xuất); FID cũ phát qua [unregistrations] để xóa ở máy chủ.
  Future<void> unregister();

  Stream<String> get registrations;

  Stream<String> get unregistrations;

  /// Dữ liệu kèm thông báo đẩy người dùng vừa bấm khi app đang chạy nền (APP-39 AC-01).
  Stream<Map<String, String>> get opened;

  /// Dữ liệu của thông báo đã mở app từ lúc app đang tắt; `null` nếu mở app cách khác.
  Future<Map<String, String>?> initialMessage();
}

/// Khởi tạo Firebase bằng thông số trong file env (không dùng google-services.json /
/// GoogleService-Info.plist). Trả `false` khi chưa cấu hình hoặc khởi tạo lỗi – app vẫn chạy, chỉ
/// không có push.
Future<bool> initFirebase(FirebaseEnv? env) async {
  if (env == null || kIsWeb) return false;
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  final apiKey = isIos ? env.iosApiKey : env.androidApiKey;
  final appId = isIos ? env.iosAppId : env.androidAppId;
  if (apiKey.isEmpty || appId.isEmpty) return false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: env.messagingSenderId,
          projectId: env.projectId,
        ),
      );
    }
    return true;
  } on Object catch (e) {
    debugPrint('[firebase] Khởi tạo lỗi: $e');
    return false;
  }
}

class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging([FirebaseMessaging? messaging])
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<void> register() => _messaging.register();

  @override
  Future<void> unregister() => _messaging.unregister();

  @override
  Stream<String> get registrations => _messaging.onRegistered;

  @override
  Stream<String> get unregistrations => _messaging.onUnregistered;

  @override
  Stream<Map<String, String>> get opened => FirebaseMessaging.onMessageOpenedApp.map(_data);

  @override
  Future<Map<String, String>?> initialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _data(message);
  }

  static Map<String, String> _data(RemoteMessage message) => {
    for (final entry in message.data.entries) entry.key: '${entry.value}',
  };
}

/// Chưa cấu hình Firebase: không làm gì.
class DisabledPushMessaging implements PushMessaging {
  const DisabledPushMessaging();

  @override
  bool get isAvailable => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> register() async {}

  @override
  Future<void> unregister() async {}

  @override
  Stream<String> get registrations => const Stream.empty();

  @override
  Stream<String> get unregistrations => const Stream.empty();

  @override
  Stream<Map<String, String>> get opened => const Stream.empty();

  @override
  Future<Map<String, String>?> initialMessage() async => null;
}

/// Firebase đã khởi tạo xong trong bootstrap() thì dùng FCM, không thì bản tắt.
@Riverpod(keepAlive: true)
PushMessaging pushMessaging(Ref ref) =>
    Firebase.apps.isNotEmpty ? FirebasePushMessaging() : const DisabledPushMessaging();
