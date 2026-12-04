/// Quy tắc tên đăng nhập và mật khẩu của người chơi (APP-52 BR-02, BR-04; mật khẩu dùng chung với
/// APP-50, APP-51 – QĐ-70). App kiểm tra để trải nghiệm tốt hơn; máy chủ kiểm tra lại
/// (`UsernamePolicy`, `PasswordPolicy` ở backend).
library;

import 'package:flutter/services.dart';

const usernameMinLength = 4;
const usernameMaxLength = 20;
const passwordMinLength = 8;
const passwordMaxLength = 20;

final _usernamePattern = RegExp(r'^[a-z0-9_]{4,20}$');
final _invalidUsernameChar = RegExp('[^a-z0-9_]');

/// BR-02, V-02: 4–20 ký tự, chỉ chữ thường a–z, số 0–9 và dấu _.
bool isValidUsername(String username) => _usernamePattern.hasMatch(username);

/// Bộ lọc ô Tên đăng nhập (AC-01, BR-02): đổi chữ hoa thành chữ thường, loại ký tự không hợp lệ.
/// Gõ ký tự lạ thì không hiện; dán chuỗi có ký tự lạ thì loại bỏ và báo qua [onPasteRejected] (E2).
class UsernameInputFormatter extends TextInputFormatter {
  UsernameInputFormatter({this.onPasteRejected});

  final VoidCallback? onPasteRejected;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final lowered = newValue.text.toLowerCase();
    final cleaned = lowered.replaceAll(_invalidUsernameChar, '');
    final removed = lowered.length - cleaned.length;
    if (removed > 0 && newValue.text.length - oldValue.text.length > 1) {
      // Chèn nhiều ký tự cùng lúc = dán
      onPasteRejected?.call();
    }
    if (cleaned == newValue.text) return newValue;
    final cursor = (newValue.selection.baseOffset - removed).clamp(0, cleaned.length);
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// Kết quả kiểm tra mật khẩu theo BR-04, dùng cho danh sách điều kiện dưới ô Mật khẩu (AC-03).
class PasswordRules {
  const PasswordRules({
    this.lengthOk = false,
    this.hasUpper = false,
    this.hasLower = false,
    this.hasDigit = false,
    this.hasSpecial = false,
    this.hasSpace = false,
  });

  factory PasswordRules.of(String password) {
    final runes = password.runes.toList();
    var upper = false;
    var lower = false;
    var digit = false;
    var special = false;
    var space = false;
    for (final rune in runes) {
      final ch = String.fromCharCode(rune);
      if (_space.hasMatch(ch)) {
        space = true;
      } else if (_upper.hasMatch(ch)) {
        upper = true;
      } else if (_lower.hasMatch(ch)) {
        lower = true;
      } else if (_digit.hasMatch(ch)) {
        digit = true;
      } else if (!_letter.hasMatch(ch)) {
        // Chữ có dấu tính là chữ cái, không phải ký tự đặc biệt
        special = true;
      }
    }
    return PasswordRules(
      lengthOk: runes.length >= passwordMinLength && runes.length <= passwordMaxLength,
      hasUpper: upper,
      hasLower: lower,
      hasDigit: digit,
      hasSpecial: special,
      hasSpace: space,
    );
  }

  static final _upper = RegExp(r'\p{Lu}', unicode: true);
  static final _lower = RegExp(r'\p{Ll}', unicode: true);
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'\p{Nd}', unicode: true);
  static final _space = RegExp(r'[\s\p{Z}]', unicode: true);

  final bool lengthOk;
  final bool hasUpper;
  final bool hasLower;
  final bool hasDigit;
  final bool hasSpecial;
  final bool hasSpace;

  /// Điều kiện "Chữ hoa, chữ thường, số, ký tự đặc biệt".
  bool get complexityOk => hasUpper && hasLower && hasDigit && hasSpecial;

  /// V-04: đạt toàn bộ BR-04 (kể cả không chứa dấu cách).
  bool get isValid => lengthOk && complexityOk && !hasSpace;
}
