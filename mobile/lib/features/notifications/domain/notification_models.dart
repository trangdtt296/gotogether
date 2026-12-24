/// Dữ liệu APP-39 (docs/srs/APP-39.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

@freezed
abstract class NotificationList with _$NotificationList {
  const factory NotificationList({
    required List<AppNotification> items,
    required bool hasMore,
    required int unreadCount,
  }) = _NotificationList;

  factory NotificationList.fromJson(Map<String, dynamic> json) => _$NotificationListFromJson(json);
}

@freezed
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required int id,

    /// Mã MSG; `MANUAL` là thông báo đội vận hành gửi từ ADM-21
    required String type,
    required String category,
    required String body,
    required DateTime createdAt,
    required bool read,

    /// Chỉ có ở thông báo gửi từ ADM-21
    String? title,
    String? route,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);
}
