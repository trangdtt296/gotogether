import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';

class _Sink implements AnalyticsSink {
  final events = <(String, Map<String, Object>)>[];

  @override
  Future<void> logEvent(String name, Map<String, Object> params) async =>
      events.add((name, params));
}

enum _Kind { email }

/// Tên sự kiện Firebase Analytics dành riêng, app không được dùng.
const _reserved = {
  'ad_activeview',
  'ad_click',
  'ad_exposure',
  'ad_query',
  'ad_reward',
  'adunit_exposure',
  'app_background',
  'app_clear_data',
  'app_exception',
  'app_remove',
  'app_store_refund',
  'app_store_subscription_cancel',
  'app_store_subscription_convert',
  'app_store_subscription_renew',
  'app_upgrade',
  'app_update',
  'error',
  'first_open',
  'first_visit',
  'in_app_purchase',
  'notification_dismiss',
  'notification_foreground',
  'notification_open',
  'notification_receive',
  'os_update',
  'screen_view',
  'session_start',
  'session_start_with_rollout',
  'user_engagement',
};

void main() {
  group('KAN-20: bộ ghi sự kiện', () {
    test('sự kiện trước khi Firebase sẵn sàng được giữ lại rồi gửi đúng thứ tự', () {
      final tracker = AppAnalyticsTracker(printInDebug: false)
        ..track('app_open', {'source': 'icon'})
        ..track('launch_route', {'target': '/home', 'durationMs': 42});
      final sink = _Sink();

      tracker
        ..attach(sink)
        ..track('login_view');

      expect(sink.events.map((e) => e.$1), ['app_open', 'launch_route', 'login_view']);
      expect(sink.events.first.$2, {'source': 'icon'});
      expect(tracker.pendingCount, 0);
    });

    test('không có Firebase thì bỏ hàng đợi, không giữ thêm', () {
      final tracker = AppAnalyticsTracker(printInDebug: false)
        ..track('app_open')
        ..detach()
        ..track('login_view');

      expect(tracker.pendingCount, 0);
    });

    test('hàng đợi tối đa 50 sự kiện, bỏ cái cũ nhất', () {
      final tracker = AppAnalyticsTracker(printInDebug: false);
      for (var i = 0; i < 60; i++) {
        tracker.track('e$i');
      }
      final sink = _Sink();
      tracker.attach(sink);

      expect(sink.events, hasLength(AppAnalyticsTracker.maxPending));
      expect(sink.events.first.$1, 'e10');
    });

    test('tham số theo giới hạn Firebase: bỏ null, bool / enum / danh sách thành chuỗi', () {
      final params = analyticsParams({
        'missionId': 5,
        'accuracy': 8.5,
        'mocked': false,
        'code': null,
        'kind': _Kind.email,
        'ids': [1, 2],
        'long': 'x' * 150,
        'has-dash': 'a',
      });

      expect(params, {
        'missionId': 5,
        'accuracy': 8.5,
        'mocked': 'false',
        'kind': 'email',
        'ids': '1,2',
        'long': 'x' * 100,
        'has_dash': 'a',
      });
    });

    test('tối đa 25 tham số', () {
      final params = analyticsParams({for (var i = 0; i < 30; i++) 'p$i': i});
      expect(params, hasLength(25));
    });

    test('mọi tên sự kiện trong app hợp lệ với Firebase và không trùng tên dành riêng', () {
      final names = <String>{};
      final direct = RegExp(r"""\.track\(\s*'([^']+)'""");
      // Hàm phụ _track(event, …) truyền tên sự kiện; _track(result) chỉ truyền kết quả
      final helper = RegExp(r"""(?<![.\w])_track\(\s*'([^']+)'""");
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        final src = f.readAsStringSync();
        names.addAll(direct.allMatches(src).map((m) => m.group(1)!));
        if (src.contains('void _track(String event')) {
          names.addAll(helper.allMatches(src).map((m) => m.group(1)!));
        }
      }
      names.addAll(['login_google', 'login_apple']); // socialLoginEvent

      expect(names, isNotEmpty);
      for (final n in names) {
        expect(RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{0,39}$').hasMatch(n), isTrue, reason: n);
        expect(
          _reserved.contains(n) || RegExp('^(firebase_|google_|ga_)').hasMatch(n),
          isFalse,
          reason: n,
        );
      }
    });
  });
}
