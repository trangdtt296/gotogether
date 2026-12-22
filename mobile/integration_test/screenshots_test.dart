// Chụp màn hình thật cho SRS (docs/srs/images). Không phải test nghiệp vụ, không chạy trong CI.
// Chạy với backend dùng database dữ liệu mẫu (scripts/screenshots/seed.mjs), xem scripts/screenshots/README.md.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/bootstrap.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/app_router.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:integration_test/integration_test.dart';

/// Tài khoản mẫu và các màn cần chụp truyền qua --dart-define:
///   SHOTS_USER, SHOTS_PASSWORD: tài khoản mẫu (bỏ trống thì chụp khi chưa đăng nhập)
///   SHOTS_PAGES: danh sách "tên=đường dẫn" cách nhau bởi dấu ;
const _user = String.fromEnvironment('SHOTS_USER');
const _password = String.fromEnvironment('SHOTS_PASSWORD');
const _pages = String.fromEnvironment('SHOTS_PAGES');
const _wait = Duration(milliseconds: int.fromEnvironment('SHOTS_WAIT_MS', defaultValue: 2500));

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('chụp màn hình SRS', (tester) async {
    final env = AppEnv.fromDefines();
    final local = ProviderContainer();
    final prefs = local.read(localPrefsStorageProvider);
    final tokens = local.read(tokenStorageProvider);
    await tokens.clear();
    await prefs.markOnboardingSeen();
    if (_user.isNotEmpty) {
      final session = await _login(env.apiBaseUrl, await prefs.readOrCreateDeviceId());
      await tokens.save(access: session.access, refresh: session.refresh);
      await prefs.markOnboardingDone();
    }
    local.dispose();

    await bootstrap(env);
    await _settle(tester);
    await binding.convertFlutterSurfaceToImage();

    final container = ProviderScope.containerOf(tester.element(find.byType(GoTogetherApp)));
    final router = container.read(appRouterProvider);
    for (final entry in _pages.split(';').where((e) => e.contains('='))) {
      final cut = entry.indexOf('=');
      final name = entry.substring(0, cut);
      final path = entry.substring(cut + 1);
      // Đóng hộp thoại / bảng còn mở của màn trước
      router.routerDelegate.navigatorKey.currentState?.popUntil((r) => r is! PopupRoute);
      router.go(path);
      await _settle(tester);
      await binding.takeScreenshot(name);
    }
  });
}

/// Chờ dữ liệu tải và hiệu ứng chạy xong, không dùng pumpAndSettle vì có màn có hiệu ứng lặp.
Future<void> _settle(WidgetTester tester) async {
  final end = DateTime.now().add(_wait);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<({String access, String refresh})> _login(String apiBase, String deviceId) async {
  final client = HttpClient();
  try {
    final req = await client.postUrl(Uri.parse('$apiBase/auth/login'));
    req.headers.contentType = ContentType.json;
    req.write(
      jsonEncode({
        'identifier': _user,
        'password': _password,
        'device': {'deviceId': deviceId, 'deviceName': 'iPhone', 'platform': 'IOS'},
      }),
    );
    final res = await req.close();
    final body = jsonDecode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
    if (res.statusCode != 200) throw StateError('Đăng nhập tài khoản mẫu lỗi: ${body['code']}');
    final t = body['tokens'] as Map<String, dynamic>;
    return (access: t['accessToken'] as String, refresh: t['refreshToken'] as String);
  } finally {
    client.close();
  }
}
