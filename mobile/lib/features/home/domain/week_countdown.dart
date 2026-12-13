/// Đếm ngược tới hạn chót tuần chơi (APP-07 BR-03). Hạn chót lấy từ máy chủ theo mùa (QĐ-75).
library;

/// BR-03: còn từ 1 ngày trở lên hiện "Còn x ngày y giờ"; dưới 24 giờ hiện "Còn x giờ y phút".
String formatWeekCountdown(Duration remaining) {
  final r = remaining.isNegative ? Duration.zero : remaining;
  if (r.inDays >= 1) return 'Còn ${r.inDays} ngày ${r.inHours % 24} giờ';
  return 'Còn ${r.inHours} giờ ${r.inMinutes % 60} phút';
}
