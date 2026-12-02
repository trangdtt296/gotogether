import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:material_ui/material_ui.dart';

/// Khởi tạo chung cho mọi flavor. Firebase, logger… thêm ở đây khi cần (KAN-16).
void bootstrap(AppEnv env) {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  runApp(
    ProviderScope(
      // Không tự gọi lại khi lỗi; người dùng bấm "Thử lại" trên banner (APP-47 BR-02)
      retry: noProviderRetry,
      overrides: [appEnvProvider.overrideWithValue(env)],
      child: const GoTogetherApp(),
    ),
  );
}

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
