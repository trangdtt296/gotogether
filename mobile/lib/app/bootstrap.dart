import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/state/provider_retry.dart';
import 'app.dart';
import 'env/app_env.dart';

/// Khởi tạo chung cho mọi flavor. Firebase, logger… thêm ở đây khi cần (KAN-16).
void bootstrap(AppEnv env) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      // Không tự gọi lại khi lỗi; người dùng bấm "Thử lại" trên banner (APP-47 BR-02)
      retry: noProviderRetry,
      overrides: [appEnvProvider.overrideWithValue(env)],
      child: const GoTogetherApp(),
    ),
  );
}
