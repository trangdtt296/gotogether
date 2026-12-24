import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/launch/app_launch.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/core/monitoring/firebase_monitoring.dart';
import 'package:gotogether/core/push/push_messaging.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Khởi tạo chung cho mọi flavor. Firebase (push, KAN-16) khởi tạo song song với việc đọc dữ liệu
/// trên máy, không làm chậm lúc mở app; lỗi hoặc chưa cấu hình thì app chạy không có push.
///
/// APP-01 Màn hình chờ (QĐ-72): màn khởi động của app (nền kem, logo, tên app, khẩu hiệu) hiện tới
/// khi Flutter vẽ khung hình đầu tiên. Trong lúc đó app chọn màn hình đầu tiên từ dữ liệu trên máy
/// rồi mở thẳng màn đó, không chờ thêm (BR-05, BR-15).
///
/// [overrides] chỉ dùng cho bài chụp màn hình SRS (integration_test/screenshots_test.dart), vd vị trí
/// cố định cho APP-17; app chạy thật không truyền.
Future<void> bootstrap(AppEnv env, {List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  final firebaseReady = initFirebase(env.firebase)
      .timeout(_launchReadTimeout, onTimeout: () => false);

  final container = ProviderContainer(
    // Không tự gọi lại khi lỗi; người dùng bấm "Thử lại" trên banner (APP-47 BR-02)
    retry: noProviderRetry,
    overrides: [appEnvProvider.overrideWithValue(env), ...overrides],
  );

  final analytics = container.read(analyticsTrackerProvider)..track('app_open', {'source': 'icon'});
  final sw = Stopwatch()..start();
  // APP-42 BR-14: đọc bộ giao diện song song để khung hình đầu tiên đã đúng màu
  final designReady = container
      .read(appDesignProvider.notifier)
      .restore()
      .timeout(_launchReadTimeout, onTimeout: () {});
  // Không để màn hình đen: đọc dữ liệu trên máy quá lâu thì vẫn mở màn hình dự phòng.
  final path = await resolveLaunchPath(
    tokens: container.read(tokenStorageProvider),
    prefs: container.read(localPrefsStorageProvider),
  ).timeout(_launchReadTimeout, onTimeout: () => launchFallbackPath);
  container.read(launchPathProvider.notifier).set(path);
  await designReady;
  // KAN-20: Firebase xong thì gửi các sự kiện đang chờ (app_open) và bật Crashlytics
  await startMonitoring(firebaseReady: await firebaseReady, tracker: analytics);
  analytics.track('launch_route', {'target': path, 'durationMs': sw.elapsedMilliseconds});

  runApp(UncontrolledProviderScope(container: container, child: const GoTogetherApp()));

  // APP-47 BR-11: gọi ngầm cấu hình hệ thống sau khi màn hình đầu tiên đã hiện
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(container.read(systemOverlayControllerProvider.notifier).refreshConfig()),
  );
}

/// Thời gian chờ tối đa khi đọc kho bảo mật lúc mở app (chỉ để chống treo, bình thường vài chục ms).
const _launchReadTimeout = Duration(seconds: 3);

/// Font Nunito và Be Vietnam Pro nhúng trong app dùng giấy phép SIL OFL 1.1 – hiện trong trang giấy phép.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in const [
      ('Nunito', 'assets/fonts/OFL-Nunito.txt'),
      ('Be Vietnam Pro', 'assets/fonts/OFL-BeVietnamPro.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([pkg], await rootBundle.loadString(file));
    }
  });
}
