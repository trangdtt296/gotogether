import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics_tracker.g.dart';

/// Ghi nhận sự kiện đo lường theo SRS (vd app_open, splash_route, splash_error).
///
/// Tạm ghi log ở chế độ dev; khi làm KAN-20 ([SETUP-12]) sẽ nối SDK thật tại đây.
abstract interface class AnalyticsTracker {
  void track(String event, [Map<String, Object?> params = const {}]);
}

class LogAnalyticsTracker implements AnalyticsTracker {
  const LogAnalyticsTracker();

  @override
  void track(String event, [Map<String, Object?> params = const {}]) {
    if (kDebugMode) {
      debugPrint('[analytics] $event $params');
    }
  }
}

@Riverpod(keepAlive: true)
AnalyticsTracker analyticsTracker(Ref ref) => const LogAnalyticsTracker();
