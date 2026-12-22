/// Lịch nhắc tuần app tự đặt trên máy (APP-39 BR-03, QĐ-82, QĐ-75): máy chủ không gửi, không lưu
/// trong hộp thông báo APP-39 (BR-04).
library;

import 'package:flutter/foundation.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/time/vn_time.dart';

/// Mã thông báo cục bộ cố định: đặt lại thì thay đúng thông báo cũ, không bị trùng.
const newWeekReminderId = 3903;
const weekDeadlineReminderId = 3904;

/// Giờ nhắc theo giờ Việt Nam, không theo múi giờ của máy (BR-03).
const newWeekReminderHour = 7;
const weekDeadlineReminderHour = 18;

/// Một thông báo cục bộ cần hẹn giờ.
@immutable
class WeeklyReminder {
  const WeeklyReminder({
    required this.id,
    required this.code,
    required this.at,
    required this.body,
  });

  final int id;

  /// MSG-39-03 hoặc MSG-39-04.
  final String code;

  /// Thời điểm hiện (UTC).
  final DateTime at;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is WeeklyReminder &&
      other.id == id &&
      other.code == code &&
      other.at == at &&
      other.body == body;

  @override
  int get hashCode => Object.hash(id, code, at, body);

  @override
  String toString() => 'WeeklyReminder($code, $at, $body)';
}

/// [hour]:00 giờ Việt Nam của ngày (theo giờ Việt Nam) chứa [instant], trả về UTC.
DateTime vietnamHourOfDay(DateTime instant, int hour) {
  final local = toVietnamTime(instant);
  return DateTime.utc(local.year, local.month, local.day, hour).subtract(vietnamUtcOffset);
}

/// Các nhắc cần đặt cho thành phố đang xem, tính lúc [now] (giờ máy chủ).
///
/// - MSG-39-03: 07:00 ngày đầu tuần sau ([nextWeekStartsAt]); không còn tuần sau thì không đặt
///   (AT-21).
/// - MSG-39-04: 18:00 ngày cuối tuần này ([weekEndsAt]) cho nhóm [groupName]; không đặt khi chưa
///   có nhóm ở thành phố này hoặc nhóm đã có nhiệm vụ hoàn thành trong tuần (AT-19).
///
/// Giờ nhắc đã qua thì bỏ.
List<WeeklyReminder> planWeeklyReminders({
  required DateTime now,
  required String cityName,
  DateTime? nextWeekStartsAt,
  DateTime? weekEndsAt,
  String? groupName,
  int completedCount = 0,
}) {
  final result = <WeeklyReminder>[];
  if (nextWeekStartsAt != null) {
    final at = vietnamHourOfDay(nextWeekStartsAt, newWeekReminderHour);
    if (at.isAfter(now)) {
      result.add(
        WeeklyReminder(
          id: newWeekReminderId,
          code: MsgCode.MSG_39_03,
          at: at,
          body: msgBody(MsgCode.MSG_39_03, {'thành phố': cityName}),
        ),
      );
    }
  }
  if (weekEndsAt != null && groupName != null && completedCount == 0) {
    final at = vietnamHourOfDay(weekEndsAt, weekDeadlineReminderHour);
    if (at.isAfter(now)) {
      result.add(
        WeeklyReminder(
          id: weekDeadlineReminderId,
          code: MsgCode.MSG_39_04,
          at: at,
          body: msgBody(MsgCode.MSG_39_04, {'thành phố': cityName, 'tên nhóm': groupName}),
        ),
      );
    }
  }
  return result;
}
