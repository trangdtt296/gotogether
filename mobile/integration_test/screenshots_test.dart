// Chụp màn hình thật cho SRS (docs/srs/images). Không phải test nghiệp vụ, không chạy trong CI.
// Chạy với backend dùng database dữ liệu mẫu (scripts/screenshots/seed.mjs), xem scripts/screenshots/README.md.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/bootstrap.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/app_router.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:gotogether/features/checkins/domain/fail_models.dart';
import 'package:gotogether/features/checkins/presentation/controllers/app17_checkin_controller.dart';
import 'package:integration_test/integration_test.dart';

/// Tài khoản mẫu và các màn cần chụp truyền qua --dart-define:
///   SHOTS_USER, SHOTS_PASSWORD: tài khoản mẫu (bỏ trống thì chụp khi chưa đăng nhập)
///   SHOTS_LOGIN_API: địa chỉ API để đăng nhập tài khoản mẫu, mặc định API_BASE_URL (khác khi chụp
///     lỗi mạng: app trỏ tới địa chỉ không chạy)
///   SHOTS_PAGES: danh sách "tên=đường dẫn[@cảnh][!thao tác]" cách nhau bởi dấu ;
///     cảnh: dữ liệu truyền kèm khi mở màn (xem [_extra]); thao tác: `tap:chữ` hoặc `icon:tên icon`
///   SHOTS_DESIGNS: các bộ giao diện cần chụp, vd "violet,matcha" (APP-42 BR-14); mỗi ảnh thêm hậu tố
///     tên bộ. Bỏ trống thì chụp bộ đang lưu trên máy
///   SHOTS_POSITION: "vĩ độ,kinh độ" cố định cho APP-17 (Simulator không đẩy vị trí khi chạy test)
///   SHOTS_PHOTO: đường dẫn ảnh kép mẫu cho APP-19, APP-20
const _user = String.fromEnvironment('SHOTS_USER');
const _password = String.fromEnvironment('SHOTS_PASSWORD');
const _loginApi = String.fromEnvironment('SHOTS_LOGIN_API');
const _pages = String.fromEnvironment('SHOTS_PAGES');
const _designs = String.fromEnvironment('SHOTS_DESIGNS');
const _position = String.fromEnvironment('SHOTS_POSITION');
const _photo = String.fromEnvironment('SHOTS_PHOTO');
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
      final api = _loginApi.isEmpty ? env.apiBaseUrl : _loginApi;
      final session = await _login(api, await prefs.readOrCreateDeviceId());
      await tokens.save(access: session.access, refresh: session.refresh);
      await prefs.markOnboardingDone();
    }
    local.dispose();

    await bootstrap(
      env,
      overrides: [
        if (_position.isNotEmpty) ...[
          _fixedPosition(),
          appPermissionsProvider.overrideWithValue(const _GrantedPermissions()),
        ],
      ],
    );
    await _settle(tester);
    await binding.convertFlutterSurfaceToImage();

    final container = ProviderScope.containerOf(tester.element(find.byType(GoTogetherApp)));
    final router = container.read(appRouterProvider);
    for (final design in _designs.split(',')) {
      if (design.isNotEmpty) {
        await container.read(appDesignProvider.notifier).choose(GtDesign.values.byName(design));
      }
      for (final entry in _pages.split(';').where((e) => e.contains('='))) {
        final cut = entry.indexOf('=');
        final name = entry.substring(0, cut);
        var path = entry.substring(cut + 1);
        String? action;
        String? scene;
        if (path.contains('!')) (path, action) = _split(path, '!');
        if (path.contains('@')) (path, scene) = _split(path, '@');
        // Đóng hộp thoại / bảng còn mở của màn trước
        router.routerDelegate.navigatorKey.currentState?.popUntil((r) => r is! PopupRoute);
        router.go(path, extra: scene == null ? null : _extra(scene));
        await _settle(tester);
        if (action != null) {
          await tester.tap(_finder(action).first, warnIfMissed: false);
          await _settle(tester);
        }
        await binding.takeScreenshot(design.isEmpty ? name : '$name-$design');
      }
    }
  });
}

(String, String) _split(String s, String sep) {
  final i = s.indexOf(sep);
  return (s.substring(0, i), s.substring(i + 1));
}

Finder _finder(String action) {
  final (kind, value) = _split(action, ':');
  return switch (kind) {
    'tap' => find.text(value),
    'icon' => find.byWidgetPredicate((w) => w is GtIcon && w.name.name == value),
    _ => throw ArgumentError('Thao tác không hỗ trợ: $action'),
  };
}

/// Dữ liệu màn trước truyền sang (go_router `extra`), dựng sẵn để chụp riêng từng màn.
Object _extra(String scene) {
  final now = DateTime.now();
  const email = 'minhanh.moi@example.com';
  final verified = VerifyOtpResponse(
    flow: scene == 'reset' ? OtpFlow.resetPassword : OtpFlow.register,
    verificationToken: 'shots',
    expiresAt: now.add(const Duration(minutes: 10)),
  );
  final attempt = App18Args(
    missionId: 2,
    groupId: 1,
    attemptId: 0,
    deadline: now.add(const Duration(minutes: 1, seconds: 42)),
  );
  final photo = DualPhoto(path: _photo, faceCount: 3, capturedAt: now);
  if (scene.startsWith('failed-')) {
    final code = scene.substring('failed-'.length);
    // MSG-21-01: khoảng cách và bán kính máy chủ trả (bán kính = mission.default_radius_m)
    final params = code == 'MSG-21-01' ? {'x': 350, 'bán kính': 100} : const <String, dynamic>{};
    return App21Args(missionId: 2, groupId: 1, code: code, params: params);
  }
  return switch (scene) {
    'otp' => App04OtpArgs(
      sent: OtpSent(
        email: email,
        codeSentAt: now,
        codeExpiresAt: now.add(const Duration(minutes: 5)),
        resendAvailableAt: now.add(const Duration(seconds: 45)),
      ),
      flow: OtpFlow.register,
    ),
    'register' => App52Args(email: email, session: verified),
    'reset' => App50Args(email: email, session: verified),
    'capture' => attempt,
    'review' => (attempt, photo),
    'done' => App20Args(
      result: SubmitResult(completionId: 0, completedAt: now, points: 2, memberCount: 5),
      photo: photo,
      groupId: 1,
    ),
    _ => throw ArgumentError('Cảnh không hỗ trợ: $scene'),
  };
}

/// APP-17: vị trí cố định, độ chính xác 8 m (đủ để check-in).
Override _fixedPosition() {
  final [lat, lng] = _position.split(',').map(double.parse).toList();
  final position = Position(
    latitude: lat,
    longitude: lng,
    timestamp: DateTime.now(),
    accuracy: 8,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
  return checkinPositionSourceProvider.overrideWithValue(() => Stream.value(position));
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

/// Simulator không có hộp thoại xin quyền cho test: coi như đã cấp đủ quyền khi chụp APP-17.
class _GrantedPermissions extends AppPermissions {
  const _GrantedPermissions();

  @override
  Future<AppPermissionState> read(AppPermission p, {bool deniedInSession = false}) async =>
      AppPermissionState.granted;

  @override
  Future<AppPermissionState> request(AppPermission p) async => AppPermissionState.granted;
}
