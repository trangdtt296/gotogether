/// Giờ Việt Nam (QĐ-50): thời gian lưu UTC, hiển thị và tính tuần chơi theo UTC+7 (không có giờ
/// mùa hè). Dùng các hàm này thay vì cộng tay 7 giờ.
library;

const vietnamUtcOffset = Duration(hours: 7);

/// Đổi một thời điểm sang giờ đồng hồ ở Việt Nam. Kết quả mang cờ UTC nhưng các trường
/// (giờ, ngày…) là giờ Việt Nam: chỉ dùng để hiển thị / so ngày, không gửi lại máy chủ.
DateTime toVietnamTime(DateTime instant) => instant.toUtc().add(vietnamUtcOffset);

// Các hàm định dạng dưới đây đọc thẳng các trường của tham số, không tự đổi múi giờ: gọi
// [toVietnamTime] (hoặc `toLocal()`) trước nếu cần.

const _weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];

/// Thêm số 0 cho đủ 2 chữ số: 7 → `07`.
String twoDigits(int value) => value.toString().padLeft(2, '0');

/// `HH:mm`.
String formatHourMinute(DateTime date) => '${twoDigits(date.hour)}:${twoDigits(date.minute)}';

/// `dd/MM`.
String formatDayMonth(DateTime date) => '${twoDigits(date.day)}/${twoDigits(date.month)}';

/// `dd/MM/yyyy`.
String formatDayMonthYear(DateTime date) => '${formatDayMonth(date)}/${date.year}';

/// `dd.MM.yyyy`, dấu ngày trên con tem.
String formatStampDate(DateTime date) =>
    '${twoDigits(date.day)}.${twoDigits(date.month)}.${date.year}';

/// `Thứ Hai` … `Chủ nhật`.
String weekdayLabel(DateTime date) => _weekdays[date.weekday - 1];
