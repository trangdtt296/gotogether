import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/app_router.dart';
import 'package:gotogether/app/router/open_app_route.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/push/push_messaging.dart';
import 'package:gotogether/features/notifications/data/notifications_api.dart';
import 'package:gotogether/features/notifications/data/weekly_reminders.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'push_opener.g.dart';

/// Bấm thông báo đẩy thì mở màn đích (APP-39 AC-01).
///
/// App vừa được mở từ thông báo (hoặc chưa đăng nhập) thì giữ lại, tới khi vào Trang chủ mới mở.
class PushOpener {
  PushOpener(this._ref, this._router) {
    final push = _ref.read(pushMessagingProvider);
    final subscription = push.opened.listen(_open);
    // APP-39 AT-18: bấm nhắc tuần do app tự đặt thì mở Trang chủ
    final reminders = _ref.read(localReminderSchedulerProvider);
    final reminderSubscription = reminders.opened.listen((_) => _open(weeklyReminderOpenData));
    _router.routerDelegate.addListener(_openPending);
    _ref.onDispose(() {
      unawaited(subscription.cancel());
      unawaited(reminderSubscription.cancel());
      _router.routerDelegate.removeListener(_openPending);
    });
    unawaited(
      push.initialMessage().then((data) {
        if (data != null) _open(data);
      }),
    );
    unawaited(
      reminders.launchedFromReminder().then((launched) {
        if (launched) _open(weeklyReminderOpenData);
      }, onError: (Object e) => debugPrint('[reminder] Đọc thông báo đã mở app lỗi: $e')),
    );
  }

  final Ref _ref;
  final GoRouter _router;
  Map<String, String>? _pending;

  String get _path => _router.routerDelegate.currentConfiguration.uri.path;

  void _open(Map<String, String> data) {
    if (data['route'] == null) return;
    _pending = data;
    _openPending();
  }

  void _openPending() {
    final data = _pending;
    // Chỉ mở khi đã ở trong app: các màn đăng nhập, giới thiệu sẽ chuyển trang đè lên
    if (data == null || !_insideApp(_path)) return;
    _pending = null;
    // Chờ lượt dựng trang hiện tại xong rồi mới điều hướng
    scheduleMicrotask(() => unawaited(_go(data)));
  }

  bool _insideApp(String path) => const [
    Routes.app07Home,
    Routes.app11Groups,
    Routes.app22Passport,
    Routes.app27Leaderboard,
    Routes.app40Profile,
    Routes.app39Notifications,
  ].any(path.startsWith);

  Future<void> _go(Map<String, String> data) async {
    _ref.read(analyticsTrackerProvider).track('notif_open', {'type': data['type']});
    final id = int.tryParse(data['id'] ?? '');
    if (id != null) {
      try {
        final api = _ref.read(notificationsApiProvider);
        await guardApi(() => api.markRead(id));
      } on Object catch (e) {
        debugPrint('[push] Đánh dấu đã đọc lỗi: $e');
      }
    }
    await openAppRoute(_router, data['route']!);
  }
}

@Riverpod(keepAlive: true)
PushOpener pushOpener(Ref ref) => PushOpener(ref, ref.watch(appRouterProvider));
