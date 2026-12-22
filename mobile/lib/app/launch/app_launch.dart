import 'package:flutter/foundation.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_launch.g.dart';

/// Chọn màn hình đầu tiên khi mở app, trong lúc APP-01 Màn hình chờ còn hiện (BR-05, QĐ-72).
///
/// Chạy trong lúc màn khởi động của hệ thống (logo, tên app, khẩu hiệu) còn hiện, trước khung hình
/// Flutter đầu tiên. Chỉ đọc dữ liệu trên máy (QĐ-71, NFR-02), không gọi API:
/// - chưa có phiên, chưa xem giới thiệu → APP-02
/// - chưa có phiên, đã xem giới thiệu → APP-03
/// - có phiên và có link đang chờ → màn hình của link
/// - có phiên → APP-07 (APP-07 kiểm tra phiên, điều khoản, hồ sơ với máy chủ, BR-14 / BR-15)
///
/// Không bao giờ ném lỗi: đọc kho bảo mật lỗi (vd dữ liệu khôi phục từ bản sao lưu không giải mã
/// được) thì coi như chưa có dữ liệu đó, để app luôn mở được màn hình đầu tiên.
Future<String> resolveLaunchPath({
  required TokenStorage tokens,
  required LocalPrefsStorage prefs,
}) async {
  final access = await _safeRead(tokens.readAccessToken, null);
  final refresh = await _safeRead(tokens.readRefreshToken, null);
  final hasSession =
      (access != null && access.isNotEmpty) || (refresh != null && refresh.isNotEmpty);

  if (!hasSession) {
    final seen = await _safeRead(prefs.hasSeenOnboarding, false);
    return seen ? Routes.app03Login : Routes.app02Onboarding;
  }

  final pendingLink = await _safeRead(prefs.consumePendingDeepLink, null);
  if (pendingLink != null && pendingLink.isNotEmpty) return pendingLink;
  return Routes.app07Home;
}

/// Màn hình dự phòng khi không đọc kịp dữ liệu trên máy (quá thời gian).
const String launchFallbackPath = Routes.app03Login;

Future<T> _safeRead<T>(Future<T> Function() read, T fallback) async {
  try {
    return await read();
  } on Object catch (e) {
    // Không ghi giá trị đọc được (token) vào log, chỉ ghi loại lỗi.
    debugPrint('resolveLaunchPath: đọc dữ liệu trên máy lỗi (${e.runtimeType})');
    return fallback;
  }
}

/// Màn hình đầu tiên đã chọn ở [resolveLaunchPath]; bootstrap() gán trước runApp().
@Riverpod(keepAlive: true)
class LaunchPath extends _$LaunchPath {
  @override
  String build() => Routes.app03Login;

  // Gán một lần từ bootstrap(); dùng hàm cho rõ ý thay vì setter.
  // ignore: use_setters_to_change_properties
  void set(String path) => state = path;
}
