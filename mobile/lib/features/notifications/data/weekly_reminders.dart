import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/notifications/domain/weekly_reminder_plan.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timezone/timezone.dart' as tz;

part 'weekly_reminders.g.dart';

/// Dữ liệu kèm thông báo nhắc tuần: bấm vào mở Trang chủ APP-07 (AT-18), cùng dạng dữ liệu push.
const Map<String, String> weeklyReminderOpenData = {
  'route': Routes.app07Home,
  'type': 'weekly_reminder',
};

/// Hẹn giờ thông báo cục bộ trên hệ điều hành.
abstract interface class LocalReminderScheduler {
  /// Hủy mọi nhắc tuần đã hẹn rồi hẹn [reminders].
  Future<void> replace(List<WeeklyReminder> reminders);

  Future<void> cancelAll();

  /// Người dùng bấm vào một nhắc tuần lúc app đang chạy.
  Stream<void> get opened;

  /// App vừa được mở bằng cách bấm vào một nhắc tuần.
  Future<bool> launchedFromReminder();
}

class FlutterLocalReminderScheduler implements LocalReminderScheduler {
  FlutterLocalReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _opened = StreamController<void>.broadcast();
  Future<void>? _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'weekly_reminder',
      'Nhiệm vụ mới và nhắc hạn',
      channelDescription: 'Nhắc tuần mới và hạn cuối tuần do app tự đặt',
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      // Quyền thông báo xin ở APP-06, không xin lại ở đây
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (_) => _opened.add(null),
  );

  @override
  Future<void> replace(List<WeeklyReminder> reminders) async {
    await _init();
    await cancelAll();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        // Giờ đã tính sẵn theo giờ Việt Nam rồi đổi sang UTC: không phụ thuộc múi giờ của máy
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: _details,
        // Không cần đúng tới giây, không phải xin quyền báo thức chính xác
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        body: r.body,
        payload: r.code,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await _init();
    await _plugin.cancel(id: newWeekReminderId);
    await _plugin.cancel(id: weekDeadlineReminderId);
  }

  @override
  Stream<void> get opened => _opened.stream;

  @override
  Future<bool> launchedFromReminder() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }
}

/// Đặt lại nhắc tuần (APP-39 BR-03, QĐ-82) mỗi lần Trang chủ tải dữ liệu: mở app, đổi thành phố.
///
/// Chỉ đặt khi công tắc "Nhiệm vụ mới và nhắc hạn" (APP-42) bật và hệ điều hành cho phép thông
/// báo; tắt công tắc hoặc đăng xuất thì hủy (AT-20). Mọi lỗi chỉ ghi log.
class WeeklyReminders {
  WeeklyReminders({
    required this._scheduler,
    required this._remindersEnabled,
    required this._permissionGranted,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final LocalReminderScheduler _scheduler;
  final Future<bool> Function() _remindersEnabled;
  final Future<bool> Function() _permissionGranted;
  final DateTime Function() _clock;
  HomeData? _last;

  /// Trang chủ vừa tải xong [data] của thành phố đang xem.
  Future<void> sync(HomeData data) async {
    _last = data;
    await _guard(() async {
      if (!await _permissionGranted() || !await _remindersEnabled()) {
        await _scheduler.cancelAll();
        return;
      }
      await _scheduler.replace(plan(data, _clock()));
    });
  }

  /// Người dùng gạt công tắc "Nhiệm vụ mới và nhắc hạn" ở APP-42.
  Future<void> toggled({required bool enabled}) async {
    final last = _last;
    if (enabled && last != null) {
      await sync(last);
    } else if (!enabled) {
      await _guard(_scheduler.cancelAll);
    }
  }

  /// Đăng xuất / xóa phiên: hủy nhắc của tài khoản cũ (AT-20).
  Future<void> clear() async {
    _last = null;
    await _guard(_scheduler.cancelAll);
  }

  /// Nhắc cho [data], tính theo giờ máy chủ.
  static List<WeeklyReminder> plan(HomeData data, DateTime deviceNow) => planWeeklyReminders(
    now: deviceNow.toUtc().add(data.clockOffset),
    cityName: data.city.name,
    nextWeekStartsAt: data.nextWeekStartsAt,
    weekEndsAt: data.weekEndsAt,
    groupName: data.selectedGroup?.name,
    completedCount: data.completedCount,
  );

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      debugPrint('[reminder] Đặt nhắc tuần lỗi: $e');
    }
  }
}

@Riverpod(keepAlive: true)
LocalReminderScheduler localReminderScheduler(Ref ref) => FlutterLocalReminderScheduler();

@Riverpod(keepAlive: true)
WeeklyReminders weeklyReminders(Ref ref) => WeeklyReminders(
  scheduler: ref.watch(localReminderSchedulerProvider),
  remindersEnabled: () async {
    if (!await ref.read(sessionRepositoryProvider).hasSession()) return false;
    final settings = await guardApi(ref.read(settingsApiProvider).notificationSettings);
    return settings.newMission;
  },
  permissionGranted: () async =>
      await const AppPermissions().read(AppPermission.notification) == AppPermissionState.granted,
);
