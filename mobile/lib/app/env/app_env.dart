import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_env.g.dart';

enum AppFlavor { dev, prod }

/// Cấu hình theo môi trường, đọc từ `--dart-define-from-file=env/<flavor>.json`.
///
/// Môi trường lấy từ `APP_ENV` trong file env; phải khớp `--flavor` lúc build (hằng [appFlavor] của
/// Flutter) để bản cài prod không gọi nhầm server dev và ngược lại.
class AppEnv {
  const AppEnv({
    required this.flavor,
    required this.apiBaseUrl,
    required this.webBaseUrl,
    required this.googleServerClientId,
    required this.googleIosClientId,
    required this.appleSignInEnabled,
    this.firebase,
    this.mapTileUrl = defaultMapTileUrl,
    this.apiTimeout = defaultApiTimeout,
  });

  factory AppEnv.fromDefines() {
    const envName = String.fromEnvironment('APP_ENV');
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (envName.isEmpty || apiBaseUrl.isEmpty) {
      throw StateError(
        'Thiếu cấu hình môi trường. Chạy kèm --flavor <dev|prod> '
        '--dart-define-from-file=env/<dev|prod>.json',
      );
    }
    final flavor = AppFlavor.values.where((f) => f.name == envName).firstOrNull;
    if (flavor == null) {
      throw StateError('APP_ENV "$envName" không hợp lệ, chỉ nhận: dev, prod.');
    }
    if (appFlavor == null) {
      throw StateError('Thiếu --flavor. Chạy kèm --flavor $envName.');
    }
    if (appFlavor != envName) {
      throw StateError('File env ($envName) không khớp --flavor $appFlavor.');
    }
    const webBaseUrl = String.fromEnvironment('WEB_BASE_URL');
    if (webBaseUrl.isEmpty) {
      throw StateError('Thiếu WEB_BASE_URL trong env/$envName.json (trang Điều khoản, ADM-26).');
    }
    const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
    const appleSignInEnabled = bool.fromEnvironment('APPLE_SIGN_IN_ENABLED');
    const apiTimeoutSeconds = int.fromEnvironment('API_TIMEOUT_SECONDS', defaultValue: 20);
    return AppEnv(
      flavor: flavor,
      apiBaseUrl: flavor == AppFlavor.dev ? devHostUrl(apiBaseUrl) : apiBaseUrl,
      webBaseUrl: flavor == AppFlavor.dev ? devHostUrl(webBaseUrl) : webBaseUrl,
      googleServerClientId: googleServerClientId,
      googleIosClientId: googleIosClientId,
      appleSignInEnabled: appleSignInEnabled,
      firebase: FirebaseEnv.fromDefines(),
      // Giá trị lúc phân tích là mặc định, lúc build lấy từ file env
      // ignore: avoid_redundant_argument_values
      mapTileUrl: const String.fromEnvironment('MAP_TILE_URL', defaultValue: defaultMapTileUrl),
      // Giá trị lúc phân tích là mặc định, lúc build lấy từ file env
      // ignore: avoid_redundant_argument_values
      apiTimeout: const Duration(seconds: apiTimeoutSeconds),
    );
  }

  /// Một file env dev dùng cho cả hai: ghi `localhost`, máy ảo Android gọi máy tính qua `10.0.2.2`.
  @visibleForTesting
  static String devHostUrl(String url) => defaultTargetPlatform == TargetPlatform.android
      ? url.replaceFirst('//localhost', '//10.0.2.2')
      : url;

  final AppFlavor flavor;
  final String apiBaseUrl;

  /// Địa chỉ web công khai (trang Điều khoản / Chính sách của ADM-26), vd `https://gotogether.vn`.
  final String webBaseUrl;

  /// Web client ID (OAuth) của GoTogether, để Google cấp ID token cho backend xác minh (APP-03
  /// A1). Trống = chưa cấu hình đăng nhập Google thật.
  final String googleServerClientId;

  /// iOS client ID (OAuth), chỉ iOS dùng. Đi kèm `GOOGLE_IOS_URL_SCHEME` (ID viết ngược) trong
  /// `ios/Flutter/<flavor>*.xcconfig`.
  final String googleIosClientId;

  /// Đã bật Sign in with Apple cho Bundle ID của flavor này (APP-03 A9, QĐ-46, chỉ iOS). Cần tài
  /// khoản Apple Developer trả phí và capability "Sign in with Apple" trong Xcode.
  final bool appleSignInEnabled;

  /// Cấu hình Firebase (push FCM, KAN-16); `null` = chưa cấu hình, app chạy không có push.
  final FirebaseEnv? firebase;

  /// Ô bản đồ (APP-09). Máy chủ công cộng của OpenStreetMap chỉ hợp cho lượng dùng nhỏ.
  static const defaultMapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Mẫu địa chỉ ô bản đồ `{z}/{x}/{y}`, đổi bằng `MAP_TILE_URL` trong file env.
  final String mapTileUrl;

  /// Thời gian chờ máy chủ trả lời một lệnh gọi API.
  static const defaultApiTimeout = Duration(seconds: 20);

  /// Đổi bằng `API_TIMEOUT_SECONDS` trong file env: máy chủ tự tắt khi không có người dùng (Render
  /// Free, QĐ-82) mất 1–3 phút để khởi động lại, nên bản chạy trên Render đặt dài hơn.
  final Duration apiTimeout;

  bool get isDev => flavor == AppFlavor.dev;
}

/// Thông số Firebase project của flavor (Firebase console → Project settings → Your apps). Không
/// phải khóa bí mật, nhưng mỗi flavor dùng 1 project riêng: `gotogether-dev`, `gotogether-prod`.
class FirebaseEnv {
  const FirebaseEnv({
    required this.projectId,
    required this.messagingSenderId,
    required this.androidApiKey,
    required this.androidAppId,
    required this.iosApiKey,
    required this.iosAppId,
  });

  final String projectId;
  final String messagingSenderId;
  final String androidApiKey;
  final String androidAppId;
  final String iosApiKey;
  final String iosAppId;

  /// `null` khi chưa điền FIREBASE_PROJECT_ID / FIREBASE_MESSAGING_SENDER_ID.
  static FirebaseEnv? fromDefines() {
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    if (projectId.isEmpty || senderId.isEmpty) return null;
    return const FirebaseEnv(
      projectId: projectId,
      messagingSenderId: senderId,
      androidApiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
      androidAppId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
      iosApiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY'),
      iosAppId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    );
  }
}

/// Được ghi đè trong bootstrap() bằng giá trị thật: `appEnvProvider.overrideWithValue(env)`.
@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => throw UnimplementedError('appEnvProvider chưa được khởi tạo');
