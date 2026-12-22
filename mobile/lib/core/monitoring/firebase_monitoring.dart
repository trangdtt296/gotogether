import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';

/// KAN-20: nối đo lường và giám sát lỗi với Firebase sau khi Firebase khởi tạo xong.
///
/// - Sự kiện đo lường gửi Firebase Analytics; không đặt user id, không gửi dữ liệu cá nhân.
/// - Crash và lỗi chưa bắt được gửi Crashlytics (NFR-08: crash-free ≥ 99,5%).
/// - Bản debug không gửi gì (tránh lẫn số liệu khi phát triển), chỉ in log.
Future<void> startMonitoring({
  required bool firebaseReady,
  required AnalyticsTracker tracker,
}) async {
  final appTracker = tracker is AppAnalyticsTracker ? tracker : null;
  if (!firebaseReady) {
    appTracker?.detach();
    return;
  }
  const send = !kDebugMode;
  try {
    final analytics = FirebaseAnalytics.instance;
    await analytics.setAnalyticsCollectionEnabled(send);
    appTracker?.attach(_FirebaseAnalyticsSink(analytics));

    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(send);
    if (!send) return;
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      unawaited(crashlytics.recordFlutterFatalError(details));
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashlytics.recordError(error, stack, fatal: true));
      return true;
    };
  } on Object catch (e) {
    // Giám sát lỗi không được chặn việc mở app
    debugPrint('[monitoring] Khởi tạo lỗi: $e');
    appTracker?.detach();
  }
}

class _FirebaseAnalyticsSink implements AnalyticsSink {
  const _FirebaseAnalyticsSink(this._analytics);

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logEvent(String name, Map<String, Object> params) =>
      _analytics.logEvent(name: name, parameters: params.isEmpty ? null : params);
}
