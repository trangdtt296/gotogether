import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Lưu ảnh chụp của integration_test/screenshots_test.dart vào thư mục SHOTS_OUT.
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final dir = Platform.environment['SHOTS_OUT'] ?? 'build/screenshots';
    final file = File('$dir/$name.png');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    return true;
  },
);
