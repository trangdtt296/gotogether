/// Giờ Việt Nam (QĐ-50): thời gian lưu UTC, hiển thị và tính tuần chơi theo UTC+7 (không có giờ
/// mùa hè). Dùng các hàm này thay vì cộng tay 7 giờ.
library;

const vietnamUtcOffset = Duration(hours: 7);

/// Đổi một thời điểm sang giờ đồng hồ ở Việt Nam. Kết quả mang cờ UTC nhưng các trường
/// (giờ, ngày…) là giờ Việt Nam: chỉ dùng để hiển thị / so ngày, không gửi lại máy chủ.
DateTime toVietnamTime(DateTime instant) => instant.toUtc().add(vietnamUtcOffset);

String _two(int v) => v.toString().padLeft(2, '0');

/// `dd/MM/yyyy` theo các trường của [date] (đổi múi giờ trước nếu cần).
String formatDayMonthYear(DateTime date) => '${_two(date.day)}/${_two(date.month)}/${date.year}';
