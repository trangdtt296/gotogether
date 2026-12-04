import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'client_platform.g.dart';

/// Nền tảng của app: giá trị gửi lên API (`platform`) và tên hiển thị của thiết bị.
/// Dùng [defaultTargetPlatform] (không dùng `dart:io`) để test đổi được bằng
/// `debugDefaultTargetPlatformOverride` hoặc override provider.
enum ClientPlatform {
  @JsonValue('ANDROID')
  android('ANDROID', 'Android'),
  @JsonValue('IOS')
  ios('IOS', 'iOS');

  ClientPlatform(this.apiValue, this.deviceName);

  final String apiValue;
  final String deviceName;

  static ClientPlatform get current =>
      defaultTargetPlatform == TargetPlatform.iOS ? ClientPlatform.ios : ClientPlatform.android;
}

@Riverpod(keepAlive: true)
ClientPlatform clientPlatform(Ref ref) => ClientPlatform.current;
