/// Định dạng email dùng chung các màn hình nhập email (APP-49 V-04, BR-03). Máy chủ kiểm tra lại
/// bằng cùng quy tắc (`EmailFormat` ở backend).
library;

/// QĐ-73: email tối đa 100 ký tự.
const emailMaxLength = 100;

final _emailPattern = RegExp(
  r"^[a-z0-9._%+'-]+@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}$",
  caseSensitive: false,
);

/// BR-03: bỏ khoảng trắng đầu, cuối và đổi về chữ thường.
String normalizeEmailInput(String raw) => raw.trim().toLowerCase();

/// V-04: dạng ten@tenmien.duoi, tối đa 100 ký tự (QĐ-73).
bool isValidEmail(String email) =>
    email.length <= emailMaxLength &&
    _emailPattern.hasMatch(email) &&
    !email.startsWith('.') &&
    !email.contains('..') &&
    !email.contains('.@');
