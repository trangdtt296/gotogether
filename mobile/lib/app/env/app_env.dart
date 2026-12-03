import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_env.g.dart';

enum AppFlavor { dev, prod }

/// Cấu hình theo môi trường, đọc từ `--dart-define-from-file=env/<flavor>.json`.
class AppEnv {
  const AppEnv({
    required this.flavor,
    required this.apiBaseUrl,
    required this.googleServerClientId,
  });

  factory AppEnv.fromDefines({required AppFlavor expected}) {
    const envName = String.fromEnvironment('APP_ENV');
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (envName.isEmpty || apiBaseUrl.isEmpty) {
      throw StateError(
        'Thiếu cấu hình môi trường. Chạy kèm --dart-define-from-file=env/${expected.name}.json',
      );
    }
    if (envName != expected.name) {
      throw StateError('File env ($envName) không khớp flavor ${expected.name}.');
    }
    const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    return AppEnv(
      flavor: expected,
      apiBaseUrl: apiBaseUrl,
      googleServerClientId: googleServerClientId,
    );
  }

  final AppFlavor flavor;
  final String apiBaseUrl;

  /// Web client ID (OAuth) của GoTogether, để Google cấp ID token cho backend xác minh (APP-03
  /// A1). Trống = chưa cấu hình đăng nhập Google thật.
  final String googleServerClientId;

  bool get isDev => flavor == AppFlavor.dev;
}

/// Được ghi đè trong bootstrap() bằng giá trị thật: `appEnvProvider.overrideWithValue(env)`.
@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => throw UnimplementedError('appEnvProvider chưa được khởi tạo');
