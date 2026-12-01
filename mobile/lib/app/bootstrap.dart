import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'env/app_env.dart';

/// Khởi tạo chung cho mọi flavor. Firebase, logger… thêm ở đây khi cần (KAN-16).
void bootstrap(AppEnv env) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [appEnvProvider.overrideWithValue(env)],
      child: const GoTogetherApp(),
    ),
  );
}
