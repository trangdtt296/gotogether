import 'package:gotogether/core/messages/msg_catalog.g.dart';

/// Quy tắc hồ sơ của APP-05 kiểm tra trên máy cho trải nghiệm tốt hơn; máy chủ kiểm tra lại tất cả.

/// BR-02: tên hiển thị 2 đến 30 ký tự.
const displayNameMinLength = 2;
const displayNameMaxLength = 30;

/// BR-03, QĐ-09: từ đủ 16 tuổi; tuổi không quá 100.
const minAge = 16;
const maxAge = 100;

/// BR-05, V-08: ảnh JPG, PNG hoặc HEIC, tối đa 10 MB.
const int avatarMaxBytes = 10 * 1024 * 1024;
const avatarExtensions = {'jpg', 'jpeg', 'png', 'heic', 'heif'};

final _spaces = RegExp(r'\s+');
final _allowedName = RegExp(r'^[\p{L}\p{M}\p{N} ._-]+$', unicode: true);

/// BR-02: bỏ khoảng trắng đầu, cuối; gộp khoảng trắng liền nhau thành một.
String normalizeDisplayName(String raw) => raw.trim().replaceAll(_spaces, ' ');

/// V-01, V-02, V-03: mã MSG của lỗi đầu tiên, hoặc `null` nếu hợp lệ.
String? displayNameError(String raw) {
  final name = normalizeDisplayName(raw);
  if (name.isEmpty) return MsgCode.MSG_05_01;
  final length = name.runes.length;
  if (length < displayNameMinLength || length > displayNameMaxLength) return MsgCode.MSG_05_02;
  if (!_allowedName.hasMatch(name)) return MsgCode.MSG_05_03;
  return null;
}

/// Kết quả kiểm tra ngày sinh (V-05, V-06, V-10).
enum BirthDateCheck { missing, invalid, underage, ok }

/// Ngày hôm nay (bỏ giờ) theo giờ máy.
DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

/// Lùi [years] năm, giữ ngày; 29/2 về 28/2 khi năm đích không nhuận.
DateTime minusYears(DateTime d, int years) {
  final year = d.year - years;
  final lastDay = DateTime(year, d.month + 1, 0).day;
  return DateTime(year, d.month, d.day > lastDay ? lastDay : d.day);
}

/// V-05, V-06 (ngày có thật, không ở tương lai, tuổi không quá 100), V-10 (từ đủ 16 tuổi).
BirthDateCheck checkBirthDate(DateTime? birthDate, DateTime now) {
  if (birthDate == null) return BirthDateCheck.missing;
  final today = dateOnly(now);
  final d = dateOnly(birthDate);
  if (d.isAfter(today) || d.isBefore(minusYears(today, maxAge))) return BirthDateCheck.invalid;
  if (d.isAfter(minusYears(today, minAge))) return BirthDateCheck.underage;
  return BirthDateCheck.ok;
}

/// Ngày sinh hiển thị dạng dd/mm/yyyy (STT 7).
String formatBirthDate(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)}/${d.year.toString().padLeft(4, '0')}';

/// Ngày sinh gửi máy chủ dạng yyyy-MM-dd.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

String _two(int v) => v.toString().padLeft(2, '0');
