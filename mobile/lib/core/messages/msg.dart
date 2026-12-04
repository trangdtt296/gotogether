import 'package:gotogether/core/messages/msg_catalog.g.dart';

/// Đọc bảng MSG (`msg_catalog.g.dart`, sinh từ contracts/messages). Dùng các hàm này thay vì
/// `msgCatalog[...]!` để mọi chỗ điền tham số và tách nút giống nhau.

/// Thông tin MSG theo mã. Mã không có trong danh mục là lỗi lập trình (sai hằng `MsgCode`).
MsgInfo msgInfo(String code) =>
    msgCatalog[code] ?? (throw ArgumentError.value(code, 'code', 'Không có trong msg-catalog'));

/// Nội dung MSG đã điền giá trị tham số `{tên}` (QĐ-47: không ghi cứng con số).
String msgBody(String code, [Map<String, Object?> params = const {}]) =>
    fillMsgParams(msgInfo(code).body, params);

/// Thay `{tên}` trong nội dung MSG bằng giá trị tương ứng (QĐ-47: không ghi cứng con số).
String fillMsgParams(String body, Map<String, Object?> params) {
  var result = body;
  params.forEach((name, value) => result = result.replaceAll('{$name}', '$value'));
  return result;
}

extension MsgInfoButtons on MsgInfo {
  /// Tách cột "Nút" của bảng Thông báo ("A, B") thành từng nhãn, giữ thứ tự.
  List<String> get buttonLabels =>
      buttons.split(',').map((b) => b.trim()).where((b) => b.isNotEmpty).toList();
}
