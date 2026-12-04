/// Đếm ngược tới hạn chót tuần chơi (APP-07 BR-02, BR-03; QĐ-50).
library;

import 'package:gotogether/core/time/vn_time.dart';

/// Hạn chót của tuần chứa [now]: 23:59:59 Chủ nhật giờ Việt Nam, trả về dạng UTC.
DateTime weekEndOf(DateTime now) {
  final vn = toVietnamTime(now);
  final daysToSunday = DateTime.sunday - vn.weekday;
  final sundayVn = DateTime.utc(vn.year, vn.month, vn.day + daysToSunday, 23, 59, 59);
  return sundayVn.subtract(vietnamUtcOffset);
}

/// BR-03: còn từ 1 ngày trở lên hiện "Còn x ngày y giờ"; dưới 24 giờ hiện "Còn x giờ y phút".
String formatWeekCountdown(Duration remaining) {
  final r = remaining.isNegative ? Duration.zero : remaining;
  if (r.inDays >= 1) return 'Còn ${r.inDays} ngày ${r.inHours % 24} giờ';
  return 'Còn ${r.inHours} giờ ${r.inMinutes % 60} phút';
}
